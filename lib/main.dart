import 'dart:async' show unawaited;
import 'dart:ui' show PlatformDispatcher;

import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/router/app_router.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemNavigator;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/core/services/color_slots.dart';
import 'package:budgetti/core/services/notification_service.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/notification_logic.dart';
import 'package:workmanager/workmanager.dart';
import 'package:budgetti/core/database/database.dart';
import 'package:budgetti/core/services/backup_service.dart';
import 'package:budgetti/core/services/google_auth_service.dart';
import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/core/services/google_drive_service.dart';
import 'package:budgetti/core/services/persistence_service.dart';
import 'package:budgetti/core/services/gmail_service.dart';
import 'package:budgetti/core/services/bank_sync_service.dart';
import 'package:budgetti/core/services/pocketbase_sync_service.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pocketbase/pocketbase.dart' as pb;

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task == NotificationLogic.autoBackupTask) {
      final prefs = await SharedPreferences.getInstance();
      final persistence = PersistenceService(prefs);
      final db = AppDatabase();
      final authService = GoogleAuthService();
      final driveService = GoogleDriveService(authService);
      final backupService = BackupService(db, driveService, authService);
      final notificationService = NotificationService();
      
      try {
        await notificationService.init();
        await notificationService.showBackupNotification(success: true, isProgress: true);

        final success = await backupService.performAutoBackup(persistence);

        final l10n = await backgroundL10n();
        await notificationService.showBackupNotification(
          success: success,
          message: success ? l10n.notifBackupDone : l10n.notifBackupFailed,
        );
      } catch (e) {
        debugPrint('Error in background backup task: $e');
        // No message: the localized generic failure text, not the exception.
        await notificationService.showBackupNotification(success: false);
      } finally {
        await db.close();
      }
    }

    if (task == NotificationLogic.gmailSyncTask) {
      final prefs = await SharedPreferences.getInstance();
      final persistence = PersistenceService(prefs);
      final emailEnabled = persistence.getEmailSyncEnabled();
      final pushEnabled = persistence.notificationSyncEnabled;
      if (!emailEnabled && !pushEnabled) return Future.value(true);

      final db = AppDatabase();
      final authService = GoogleAuthService();
      final notificationService = NotificationService();

      try {
        await notificationService.init();

        final gmail = GmailService(authService);
        // Drafts must carry the userId the foreground filters by: 'local'
        // pre-login, the PB id after adoptLocalData re-stamps everything —
        // a hardcoded 'local' made bg-captured drafts invisible and broke
        // category matching post-login.
        final uid = persistence.getLocalUserId();
        final sync = BankSyncService(
          db,
          gmail,
          uid.isEmpty ? 'local' : uid,
          persistence: persistence,
        );
        final newDrafts = <PendingTransaction>[];

        // The two halves are independent: a Gmail auth failure must not stop
        // the (offline, local) notification drain.
        if (emailEnabled) {
          try {
            await authService.signInSilently();
            newDrafts.addAll(
                await sync.sync(days: persistence.getEmailSyncWindowDays()));
          } catch (e) {
            debugPrint('Error in background gmail sync: $e');
          }
        }
        if (pushEnabled) {
          try {
            newDrafts.addAll(await sync.syncNotifications());
          } catch (e) {
            debugPrint('Error in background notification drain: $e');
          }
        }

        // 'skipped' rows are surfaced in the review inbox, not notified.
        final notifiable = newDrafts.where((d) => d.status == 'pending');
        for (final draft in notifiable) {
          await notificationService.showEmailTransactionNotification(
            pendingId: draft.id,
            amount: draft.parsedAmount,
            description: draft.parsedDescription,
            type: draft.suggestedType,
          );
        }
        // One summary of our own for the stack, so tapping the collapsed group
        // opens the review inbox too.
        if (notifiable.isNotEmpty) {
          await notificationService.showBankDraftsSummary();
        }
        debugPrint('Bank sync (bg): ${newDrafts.length} new drafts');
      } catch (e) {
        debugPrint('Error in background bank sync: $e');
      } finally {
        await db.close();
      }
    }

    if (task == NotificationLogic.pbSyncTask) {
      final prefs = await SharedPreferences.getInstance();
      final persistence = PersistenceService(prefs);
      if (persistence.getServerUrl().isEmpty) return Future.value(true);

      final db = AppDatabase();
      try {
        final store = pb.AsyncAuthStore(
          save: persistence.setPbAuth,
          initial: persistence.getPbAuth(),
        );
        final client = PocketBaseSyncClient(
          pb.PocketBase(persistence.getServerUrl(), authStore: store),
        );
        final service = PocketBaseSyncService(
          client,
          db,
          persistence,
          client.userId,
          afterCategoriesPull: () => backfillColorSlots(db, client.userId),
        );
        final summary = await service.sync();
        debugPrint('PocketBase sync (bg): $summary');
        // Dead token: drop the persisted session so the next foreground
        // launch lands on login instead of silently failing every sync.
        if (summary.authExpired) await persistence.setPbAuth(null);

        // The pull may have turned an estimate into the accountant's official
        // amount (entered on the web) while the app stayed closed: replan the
        // Partita IVA reminders from the database. init() sets tz.local, which
        // this isolate has not got. Its own try: a failure here is logged and
        // does not fail the task.
        try {
          final reminderService = NotificationService();
          await reminderService.init();
          final uid = client.userId.isNotEmpty
              ? client.userId
              : persistence.getLocalUserId();
          await NotificationLogic(
            reminderService,
            FinanceService(db, uid),
            persistence,
          ).updatePivaReminders();
        } catch (e) {
          debugPrint('Error replanning PIVA reminders in pb sync: $e');
        }
      } catch (e) {
        debugPrint('Error in background pb sync: $e');
      } finally {
        await db.close();
      }
    }
    return Future.value(true);
  });
}

/// Resolve the per-install local user id before the UI renders, so the Drift
/// `userId` filter (used by FinanceService) is never empty. On first Phase-3
/// launch this adopts the userId already present on existing (legacy) rows; a
/// later PocketBase login unifies everything to the PB auth id.
Future<void> _resolveLocalUserId(
    AppDatabase db, PersistenceService persistence) async {
  if (persistence.getLocalUserId().isNotEmpty) return;
  for (final t in [
    'transactions',
    'accounts',
    'categories',
    'tags',
    'budgets',
    'installments',
  ]) {
    final rows = await db.customSelect(
      'SELECT DISTINCT user_id FROM $t WHERE user_id IS NOT NULL LIMIT 1',
    ).get();
    if (rows.isNotEmpty) {
      await persistence.setLocalUserId(rows.first.read<String>('user_id'));
      return;
    }
  }
  await persistence.setLocalUserId('local');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Fonts are bundled in assets/google_fonts — never fetch (or flash a
  // Roboto fallback) at runtime, including first launch offline.
  GoogleFonts.config.allowRuntimeFetching = false;

  // Italian month/day names for DateFormat once the locale is 'it'.
  await initializeDateFormatting();

  final prefs = await SharedPreferences.getInstance();

  // Must run before runApp: loads timezone data synchronously (tz.initializeTimeZones).
  // Placing it here keeps that blocking work outside the frame measurement window.
  final notificationService = NotificationService();
  await notificationService.init();

  final db = AppDatabase();
  final persistence = PersistenceService(prefs);
  await _resolveLocalUserId(db, persistence);
  // Background notifications have no locale of their own (see backgroundL10n).
  await persistence.setSystemLanguage(PlatformDispatcher.instance.locale.languageCode);

  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      notificationServiceProvider.overrideWithValue(notificationService),
      databaseProvider.overrideWithValue(db),
    ],
  );

  // Drift only notifies streams about writes made in their own isolate, and the
  // workmanager tasks (bank capture, PocketBase sync) run in another one. So on
  // a warm resume the review inbox and the ledger still showed whatever was
  // there when the app was backgrounded — a Revolut spend captured meanwhile
  // was in the database but invisible until the process was killed and
  // relaunched. Re-run every open query instead.
  // (The listener registers itself with WidgetsBinding, which keeps it alive.)
  //
  // Also drain the Revolut and PayPal buffers on resume: a push captured while
  // the app was in the background otherwise waits for the 15-minute task or a
  // relaunch. The pass joins one already in flight (see
  // BankSyncService.syncNotifications).
  AppLifecycleListener(onResume: () async {
    db.markTablesUpdated(db.allTables);
    // The ledger's default period ends today: a day that turned while the app
    // slept moves it on.
    container.read(transactionFiltersProvider.notifier).rollDefaultRange(DateTime.now());
    unawaited(persistence.setSystemLanguage(
        PlatformDispatcher.instance.locale.languageCode));
    if (!persistence.notificationSyncEnabled) return;
    try {
      await container.read(bankSyncServiceProvider).syncNotifications();
    } catch (e) {
      debugPrint('Resume notification drain failed: $e');
    }
  });

  runApp(
    UncontrolledProviderScope(container: container,
      child: const BudgettiApp(),
    ),
  );

  // Defer all non-critical post-init work to after first frame
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    final granted = await notificationService.isPermissionGranted();
    if (!granted && prefs.getBool('notifications_enabled') != false) {
      await notificationService.requestPermissions();
    }

    // Run reminder update and workmanager init concurrently
    await Future.wait([
      container.read(notificationLogicProvider).updateDailyReminder(),
      Workmanager().initialize(callbackDispatcher),
    ]);
    await container.read(notificationLogicProvider).updateAutoBackupSchedule();
    await container.read(notificationLogicProvider).updateBankSyncSchedule();
    await container.read(notificationLogicProvider).updatePocketBaseSyncSchedule();
    // listen, not read: a provider nobody listens to does not follow the
    // providers it listens to, so a read would plan the Partita IVA reminders
    // once, here, and never again. Kept for the app's lifetime, it replans on
    // every change of the profile, the deadlines, the ledger or the language.
    container.listen(pivaRemindersSyncProvider, (_, __) {});
    // Start the live push: sync to PocketBase on every local data change.
    container.read(pocketBaseAutoSyncProvider);

    // A 401-aborted sync means the PB token is expired/revoked — it's dead
    // weight, so clear the session; the router's redirect then offers login.
    container.read(pocketBaseSyncServiceProvider).sessionExpired.addListener(
      () {
        if (!container.read(pocketBaseSyncServiceProvider).sessionExpired.value) {
          return;
        }
        container.read(authServiceProvider).logout();
      },
    );

    // Deep-link notification taps: a Partita IVA reminder to the deadlines,
    // anything else to the review inbox.
    final router = container.read(routerProvider);
    notificationService.onNotificationTap = (payload) => openFromNotification(router, payload);
    final launchPayload = await notificationService.getLaunchPayload();
    if (launchPayload != null) openFromNotification(router, launchPayload);

    // Foreground sync on launch: silently refresh the review inbox (the
    // background task is what fires notifications when the app is closed).
    final persistence = container.read(persistenceServiceProvider);
    if (persistence.getEmailSyncEnabled()) {
      try {
        await container
            .read(bankSyncServiceProvider)
            .sync(days: persistence.getEmailSyncWindowDays());
      } catch (e) {
        debugPrint('Foreground gmail sync failed: $e');
      }
    }
    if (persistence.notificationSyncEnabled) {
      try {
        await container.read(bankSyncServiceProvider).syncNotifications();
      } catch (e) {
        debugPrint('Foreground notification drain failed: $e');
      }
    }

    // Foreground PocketBase sync on launch (silently; background handles the
    // daily cadence). Only when a server is configured.
    if (container.read(persistenceServiceProvider).getServerUrl().isNotEmpty) {
      debugPrint('main: starting foreground PocketBase sync');
      try {
        final summary = await container.read(pocketBaseSyncServiceProvider).sync();
        debugPrint('main: foreground sync -> $summary');
      } catch (e) {
        debugPrint('Foreground PocketBase sync failed: $e');
      }
    }
  });
}

class BudgettiApp extends ConsumerWidget {
  const BudgettiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final settings = ref.watch(themeSettingsProvider);
    final localeSettings = ref.watch(localeSettingsProvider);

    // Keep intl (DateFormat) in step with the UI locale. In 'system' mode
    // MaterialApp resolves the platform locale itself; mirror that here.
    final intlLocale = localeSettings.resolve() ??
        (WidgetsBinding.instance.platformDispatcher.locale.languageCode == 'it'
            ? const Locale('it')
            : const Locale('en'));
    Intl.defaultLocale = intlLocale.toString();

    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        // Monet: use the wallpaper-derived scheme when available
        // (Android 12+); other palettes and unsupported platforms
        // fall back to the seed scheme.
        final dynamic = settings.palette == AppPalette.dynamic;
        return MaterialApp.router(
          title: 'Budgetti',
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: localeSettings.resolve(),
          theme: AppTheme.buildTheme(
            palette: settings.palette,
            brightness: Brightness.light,
            dynamicScheme: dynamic ? lightDynamic : null,
          ),
          darkTheme: AppTheme.buildTheme(
            palette: settings.palette,
            brightness: Brightness.dark,
            amoled: settings.amoled,
            dynamicScheme: dynamic ? darkDynamic : null,
          ),
          themeMode: settings.mode,
          routerConfig: router,
          // Every Navigator reports whether it can pop, and the last report
          // wins. Closing a root-navigator overlay (a bottom sheet, the date
          // picker) over a page pushed on a tab's own navigator reported "can't
          // pop", so the next back key left the app instead of closing the
          // page. The router sees all of its navigators; ask it as well.
          onNavigationNotification: (n) {
            SystemNavigator.setFrameworkHandlesBack(
              n.canHandlePop || router.canPop(),
            );
            return true;
          },
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
