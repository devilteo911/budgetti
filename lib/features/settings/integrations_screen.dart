import 'dart:async';
import 'dart:io';

import 'package:budgetti/core/add_rules.dart' show tileDate;
import 'package:budgetti/core/database/database.dart' show PendingTransaction;
import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/bank_sync_service.dart'
    show RevolutImportResult;
import 'package:budgetti/core/services/notification_logic.dart';
import 'package:budgetti/core/services/persistence_service.dart';
import 'package:budgetti/core/services/revolut_statement_parser.dart';
import 'package:budgetti/core/settings_rules.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/confirm_restore.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/choice_sheet.dart';
import 'package:budgetti/core/widgets/instrument/confirm_sheet.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/fields_sheet.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/notice.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/core/widgets/instrument/row.dart';
import 'package:budgetti/core/widgets/instrument/segments.dart';
import 'package:budgetti/core/widgets/instrument/switch.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/core/widgets/pb_server_sheet.dart';
import 'package:budgetti/features/import/import_preview_screen.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:intl/intl.dart';

/// What a test finds on the screen by.
class IntegrationKeys {
  IntegrationKeys._();

  static const syncNow = Key('int-sync-now');
  static const pushAll = Key('int-push-all');
  static const pullAll = Key('int-pull-all');
  static const server = Key('int-server');
  static const notice = Key('int-notice');
  static const revolut = Key('int-revolut');
  static const paypal = Key('int-paypal');
  static const readNotifications = Key('int-read-notifications');
  static const importBackup = Key('int-import-backup');
  static const driveRestore = Key('int-drive-restore');
  static const autoBackup = Key('int-auto-backup');
  static Key tab(int i) => InstrumentSegments.hitKey(i);
}

/// *Integrazioni* (`KitImpostazioni.png`): Cloud (the sync, the server, Drive and
/// Sheets), Banca (what captures the bank's own words: Widiba's e-mails,
/// Revolut's and PayPal's notifications, a statement) and Backup (the automatic
/// one, a file out, a file in), three tabs in place of a long page. The lamp is
/// the Banca notice's: lit while a capture the owner switched on cannot read
/// notifications. Every restore asks first, in a sheet.
class IntegrationsScreen extends ConsumerStatefulWidget {
  const IntegrationsScreen({super.key});

  @override
  ConsumerState<IntegrationsScreen> createState() => _IntegrationsScreenState();
}

class _IntegrationsScreenState extends ConsumerState<IntegrationsScreen>
    with WidgetsBindingObserver {
  int _tab = 0;
  bool _isLoading = false;

  /// What the phone answered about notification access; null until it has.
  bool? _notificationAccess;
  GoogleSignInAccount? _googleUser;
  StreamSubscription<GoogleSignInAccount?>? _googleUserSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeGoogleDriveState();
    _refreshNotificationAccess();
    // The auto-backup result is written by the background isolate.
    ref.read(persistenceServiceProvider).reload().then((_) {
      if (mounted) setState(() {});
    });
  }

  /// Notification access is granted on a system screen, so the only way to know
  /// it changed is to re-read it when the user comes back to the app.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshNotificationAccess();
  }

  // ponytail: unknown reads as allowed, so the lamp never lights on a guess in
  // the frame the phone takes to answer.
  bool get _accessOk => _notificationAccess ?? true;

  void _initializeGoogleDriveState() {
    final authService = ref.read(googleAuthServiceProvider);
    _googleUser = authService.currentUser;
    _googleUserSubscription = authService.onCurrentUserChanged.listen((user) {
      if (mounted) setState(() => _googleUser = user);
    });
    if (_googleUser == null) {
      authService.signInSilently();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _googleUserSubscription?.cancel();
    super.dispose();
  }

  void _say(
    String message, {
    ({String label, VoidCallback onPressed})? action,
  }) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(instrumentToast(context, message, action: action));
  }

  /// A long job: the keys that start one wait for it, the others stay.
  Future<T> _busy<T>(Future<T> Function() job) async {
    setState(() => _isLoading = true);
    try {
      return await job();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ---------- Google Drive ----------

  Future<void> _handleGoogleSignIn() async {
    try {
      await ref.read(googleAuthServiceProvider).signIn();
      if (mounted) {
        setState(() {
          _googleUser = ref.read(googleAuthServiceProvider).currentUser;
        });
        _say(context.l10n.setGoogleConnected);
      }
    } catch (e) {
      if (!mounted) return;
      _say(
        e.toString().contains('cancelled')
            ? context.l10n.setSignInCancelled
            : context.l10n.setSignInFailed(errorText(context, e)),
      );
    }
  }

  Future<void> _handleGoogleSignOut() async {
    await ref.read(googleAuthServiceProvider).signOut();
    if (mounted) setState(() => _googleUser = null);
  }

  Future<void> _backupToDrive() => _busy(() async {
    try {
      await ref.read(backupServiceProvider).backupToDrive();
      if (mounted) _say(context.l10n.setBackupDone);
    } catch (e) {
      if (mounted) {
        _say(context.l10n.setBackupFailed(errorText(context, e)));
      }
    }
  });

  Future<void> _restoreFromDrive() async {
    // Only the reads and the restore are the long jobs: choosing a backup and
    // the question wait on the owner, with the keys free.
    final l10n = context.l10n;
    try {
      final backups = await _busy(
        () => ref.read(googleDriveServiceProvider).listBackups(),
      );
      if (!mounted) return;
      if (backups.isEmpty) {
        _say(l10n.setNoBackups);
        return;
      }
      final picked = await showChoiceSheet(
        context,
        title: l10n.setSelectBackup,
        options: [
          for (final f in backups)
            ChoiceOption(
              id: f.id ?? '',
              title: f.name ?? l10n.setUnknown,
              subtitle: f.createdTime == null
                  ? null
                  : _stamp(f.createdTime!.millisecondsSinceEpoch),
            ),
        ],
      );
      final id = picked?.id;
      if (id == null || id.isEmpty) return;
      if (!mounted || !await confirmRestore(context)) return;
      await _busy(() async {
        await ref.read(backupServiceProvider).restoreFromDrive(id);
        // Restored rows carry the backup's userId/lastUpdated — claim them
        // for this user and re-arm the sync cursor or they never sync.
        await ref.read(authServiceProvider).adoptLocalData();
        // Then upload, the same chaser sync-setup's restore path runs:
        // without it the restore leaves the server holding whatever it had
        // while this device believes the backup's state — silent divergence.
        await performPocketBaseSync(ref, full: true, pull: false);
      });
      if (mounted) _say(l10n.setRestoreDone);
    } catch (e) {
      if (mounted) _say(l10n.setRestoreFailed(errorText(context, e)));
    }
  }

  // ---------- Google Sheets ----------

  Future<void> _syncSheets() => _busy(() async {
    try {
      final result = await ref.read(financeServiceProvider).syncSheets();
      _say(result.toString());
    } catch (e) {
      if (mounted) {
        _say(context.l10n.setSyncFailed(errorText(context, e)));
      }
    }
  });

  Future<void> _showSheetsConfig() async {
    final persistence = ref.read(persistenceServiceProvider);
    final l10n = context.l10n;
    final typed = await showFieldsSheet(
      context,
      title: l10n.setSheetsConfig,
      confirmLabel: l10n.commonSave,
      fields: [
        SheetField(
          label: l10n.setSpreadsheetId,
          initial: persistence.getSheetsSpreadsheetId(),
          hint: l10n.setSpreadsheetIdHint,
        ),
        SheetField(
          label: l10n.setSheetName,
          initial: persistence.getSheetsSheetName(),
          hint: l10n.setSheetNameHint,
        ),
      ],
    );
    if (typed == null) return;
    await persistence.setSheetsSpreadsheetId(typed[0]);
    await persistence.setSheetsSheetName(typed[1]);
    if (mounted) setState(() {});
  }

  // ---------- Bank email sync (Widiba) ----------

  Future<void> _syncEmailsNow() => _busy(() async {
    try {
      final persistence = ref.read(persistenceServiceProvider);
      final rows = await ref
          .read(bankSyncServiceProvider)
          .sync(days: persistence.getEmailSyncWindowDays());
      if (mounted) {
        _say(
          _newRows(rows, context.l10n.setUnreadEmails) ??
              context.l10n.setNoNewTransactions,
        );
      }
    } catch (e) {
      if (mounted) {
        _say(context.l10n.setEmailSyncFailed(errorText(context, e)));
      }
    }
  });

  /// "2 new drafts · 1 unreadable", or null when the read found nothing new.
  String? _newRows(
    List<PendingTransaction> rows,
    String Function(int) unreadable,
  ) {
    final drafts = rows.where((r) => r.status == 'pending').length;
    final skipped = rows.where((r) => r.status == 'skipped').length;
    final parts = [
      if (drafts > 0) context.l10n.setNewDrafts(drafts),
      if (skipped > 0) unreadable(skipped),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  static const _windowChoices = [7, 30, 90, 180, 365];

  Future<void> _pickEmailWindow() async {
    final persistence = ref.read(persistenceServiceProvider);
    final l10n = context.l10n;
    final current = persistence.getEmailSyncWindowDays();

    final picked = await showChoiceSheet(
      context,
      title: l10n.setSearchWindow,
      selectedId: '$current',
      options: [
        for (final d in _windowChoices)
          ChoiceOption(id: '$d', title: l10n.setDaysCount(d)),
        ChoiceOption(id: 'custom', title: l10n.setCustom),
      ],
    );
    final id = picked?.id;
    if (id == null) return;

    var days = id == 'custom' ? null : int.parse(id);
    if (id == 'custom') {
      if (!mounted) return;
      final typed = await showFieldsSheet(
        context,
        title: l10n.setDaysToScan,
        confirmLabel: l10n.commonOk,
        fields: [
          SheetField(
            label: l10n.setDaysUnit,
            initial: '$current',
            keyboardType: TextInputType.number,
          ),
        ],
      );
      final v = int.tryParse(typed?[0] ?? '');
      if (v == null || v <= 0) return;
      days = v;
    }

    await persistence.setEmailSyncWindowDays(days!);
    if (mounted) setState(() {});
  }

  // ---------- Bank notification capture (Revolut, PayPal) ----------

  Future<void> _refreshNotificationAccess() async {
    final granted = await ref
        .read(notificationListenerProvider)
        .isAccessEnabled();
    if (mounted) setState(() => _notificationAccess = granted);
  }

  /// A capture switch (Revolut's, PayPal's: one listener, one access grant, so
  /// one logic) shows whether capture is actually working — switched on AND
  /// allowed — so it never reads ON while the notice says access is missing.
  /// [isOn] / [save] are the source's own pref.
  ///
  /// Turning it on without Android's notification access stores the wish, sends
  /// the user to the system screen that grants it, and leaves the switch off;
  /// [didChangeAppLifecycleState] re-reads the real permission when they come
  /// back and the switch follows. A tap on a switch that shows off but is still
  /// waiting for access cancels the wait instead of re-arming it (the notice's
  /// key is the way back to the system screen).
  Future<void> _toggleNotificationSync({
    required bool Function() isOn,
    required Future<void> Function(bool) save,
  }) async {
    // The stored wish flips: a switch that waits for access has it on, so the
    // tap cancels the wait.
    final enabled = !isOn();
    await save(enabled);
    await ref.read(notificationLogicProvider).updateBankSyncSchedule();
    if (mounted) setState(() {});

    if (!enabled) return;
    await _refreshNotificationAccess();
    if (!mounted || _accessOk) return;

    final l10n = context.l10n;
    final go = await showConfirmSheet(
      context,
      title: l10n.setNotificationAccess,
      body: l10n.setNotificationAccessBody,
      cancelLabel: l10n.setLater,
      confirmLabel: l10n.setOpenSettings,
      confirmTone: BarButtonTone.action,
    );
    if (go) await ref.read(notificationListenerProvider).openSettings();
  }

  /// Drains every enabled push source (the service reads both prefs itself).
  Future<void> _syncNotificationsNow() => _busy(() async {
    try {
      await _refreshNotificationAccess();
      final rows = await ref.read(bankSyncServiceProvider).syncNotifications();
      if (mounted) {
        _say(
          _newRows(rows, context.l10n.setUnreadNotifications) ??
              (_accessOk
                  ? context.l10n.setNoNewNotifications
                  : context.l10n.setNotificationAccessMissing),
        );
      }
    } catch (e) {
      if (mounted) {
        _say(context.l10n.setNotificationReadFailed(errorText(context, e)));
      }
    }
  });

  /// Revolut's own CSV export, picked from storage. The phone is the only place
  /// that file can be produced, which is why this lives here and not only on the
  /// web dashboard. Rows land in the same review inbox as the notifications —
  /// nothing is written to the ledger until the user approves it.
  Future<void> _importRevolutStatement() async {
    // The toast's key outlives this screen: it holds the router, not a context.
    final router = GoRouter.of(context);
    // FileType.any, not a 'csv' extension filter: Android's document picker
    // hands CSVs over as text/comma-separated-values or octet-stream depending
    // on the provider, and the filtered picker then greys the file out.
    final result = await FilePicker.platform.pickFiles(type: FileType.any);
    final path = result?.files.single.path;
    if (path == null || !mounted) return;

    try {
      final csv = await File(path).readAsString();
      final bank = ref.read(bankSyncServiceProvider);
      final parsed = const RevolutStatementParser().parse(csv);
      RevolutImportResult? imported;
      if (parsed.rows.isEmpty) {
        // Nothing readable to preview: the notice says what the file held.
        imported = await _busy(() => bank.importStatement(csv));
      } else {
        if (!mounted) return;
        // Nothing is filed before the preview's key.
        final confirmed = await Navigator.of(context, rootNavigator: true)
            .push<bool>(
              MaterialPageRoute(
                builder: (_) => ImportPreviewScreen(
                  rows: [
                    for (final (i, d) in parsed.rows.indexed)
                      ImportRow(
                        id: '$i',
                        description: d.description,
                        date: d.date,
                        amount: d.amount,
                      ),
                  ],
                  fixedAccount: 'Revolut',
                  onConfirm: (_, _) async =>
                      imported = await bank.importStatement(csv),
                ),
              ),
            );
        if (confirmed != true) return;
      }
      final r = imported;
      if (!mounted || r == null) return;
      final parts = [
        if (r.drafts.isNotEmpty) context.l10n.setCountToReview(r.drafts.length),
        if (r.duplicates > 0) context.l10n.setCountAlreadyPresent(r.duplicates),
        if (r.unreadable > 0) context.l10n.setCountUnreadableRows(r.unreadable),
      ];
      _say(
        parts.isEmpty
            ? context.l10n.setNoTransactionsInFile
            : parts.join(', '),
        action: r.drafts.isEmpty
            ? null
            : (
                label: context.l10n.setReview,
                onPressed: () => router.push('/review-inbox'),
              ),
      );
    } catch (e) {
      if (mounted) {
        _say(context.l10n.setStatementImportFailed(errorText(context, e)));
      }
    }
  }

  // ---------- Auto backup ----------

  Future<void> _pickAutoBackupTime() async {
    final persistence = ref.read(persistenceServiceProvider);
    final bits = persistence.getAutoBackupTime().split(':');
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.tryParse(bits[0]) ?? 2,
        minute: int.tryParse(bits[1]) ?? 0,
      ),
    );
    if (picked != null) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      await persistence.setAutoBackupTime('$hh:$mm');
      await ref.read(notificationLogicProvider).updateAutoBackupSchedule();
      if (mounted) setState(() {});
    }
  }

  Future<void> _pickBackupFolder() async {
    final path = await FilePicker.platform.getDirectoryPath();
    if (path != null) {
      await ref.read(persistenceServiceProvider).setCustomBackupPath(path);
      if (mounted) setState(() {});
    }
  }

  // ---------- Data management ----------

  Future<void> _exportJson() => _busy(() async {
    try {
      await ref.read(backupServiceProvider).exportDatabase();
    } catch (e) {
      if (mounted) {
        _say(context.l10n.setBackupFailed(errorText(context, e)));
      }
    }
  });

  Future<void> _importJson() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || !mounted) return;
    final file = File(result.files.single.path!);
    if (!await confirmRestore(context, fromFile: true)) return;
    await _busy(() async {
      try {
        await ref.read(backupServiceProvider).importDatabase(file);
        // Restored rows carry the backup's userId/lastUpdated — claim them
        // for this user and re-arm the sync cursor or they never sync.
        await ref.read(authServiceProvider).adoptLocalData();
        _refreshLists();
      } catch (e) {
        if (mounted) {
          _say(context.l10n.setRestoreFailed(errorText(context, e)));
        }
      }
    });
  }

  // ---------- PocketBase sync ----------

  /// What a restore or a pull rewrote under the lists on screen.
  void _refreshLists() {
    ref.invalidate(transactionsProvider);
    ref.invalidate(categoriesProvider);
    ref.invalidate(tagsProvider);
    ref.invalidate(accountsProvider);
    ref.invalidate(budgetsProvider);
  }

  Future<void> _showPbServerSheet() async {
    if (!await showPbServerSheet(context, ref)) return;
    await ref.read(notificationLogicProvider).updatePocketBaseSyncSchedule();
    if (mounted) setState(() {});
  }

  Future<void> _syncPocketBase({
    bool full = false,
    bool pull = true,
    bool push = true,
  }) => _busy(() async {
    try {
      final summary = await performPocketBaseSync(
        ref,
        full: full,
        pull: pull,
        push: push,
      );
      if (!mounted) return;
      if (summary != null && summary.pulled > 0) _refreshLists();
      _say(
        summary == null
            ? context.l10n.setConfigureServerFirst
            : summary.toString(),
      );
    } catch (e) {
      if (mounted) _say(context.l10n.setSyncFailed(errorText(context, e)));
    }
  });

  // ---------- Build ----------

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final persistence = ref.watch(persistenceServiceProvider);

    final (display, rows) = switch (_tab) {
      0 => (_cloudDisplay(persistence), _cloudRows(persistence)),
      1 => (_bankNotice(persistence), _bankRows(persistence)),
      _ => (_backupDisplay(persistence), _backupRows(persistence)),
    };

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: InstrumentHeader(title: l10n.setIntegrations),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                child: InstrumentSegments<int>(
                  options: [
                    (value: 0, label: l10n.intTabCloud),
                    (value: 1, label: l10n.intTabBank),
                    (value: 2, label: l10n.intTabBackup),
                  ],
                  value: _tab,
                  onChanged: (v) => setState(() => _tab = v),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                child: display,
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.sheet,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    6,
                    24,
                    MediaQuery.viewPaddingOf(context).bottom + 24,
                  ),
                  child: Column(children: _withHairlines(context, rows)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The rows with their hairlines: every one but the last.
  List<Widget> _withHairlines(BuildContext context, List<_Item> items) => [
    for (var i = 0; i < items.length; i++)
      items[i].draw(context, hairline: i < items.length - 1),
  ];

  // ----- Cloud -----

  /// "Oggi" / "Ieri" / "9 dic" for the moment [millis] fell on.
  String _day(int millis) => tileDate(
    DateTime.fromMillisecondsSinceEpoch(millis),
    DateTime.now(),
    today: context.l10n.movToday,
    yesterday: context.l10n.movYesterday,
    locale: Localizations.localeOf(context).toString(),
  );

  String _time(int millis) => DateFormat.Hm(
    Localizations.localeOf(context).toString(),
  ).format(DateTime.fromMillisecondsSinceEpoch(millis));

  String _stamp(int millis) => '${_day(millis)}, ${_time(millis)}';

  /// "Yesterday, 22:10" inside a sentence: "last time yesterday, 22:10".
  String _stampInSentence(int millis) {
    final s = _stamp(millis);
    return s[0].toLowerCase() + s.substring(1);
  }

  Widget _cloudDisplay(PersistenceService persistence) {
    final l10n = context.l10n;
    final ranAt = persistence.getLastSyncRanAt();
    final outcome = ranAt == 0
        ? SyncOutcome.never
        : syncOutcome(persistence.getLastSyncOutcome());
    final day = ranAt == 0 ? '' : _day(ranAt);
    final caption = switch (outcome) {
      SyncOutcome.never => l10n.setNeverSynced,
      SyncOutcome.inSync => l10n.intSyncInStep(day),
      SyncOutcome.changed => l10n.intSyncDetail(
        day,
        persistence.getLastSyncSummary(),
      ),
      SyncOutcome.failed => l10n.intSyncFailed(day),
      SyncOutcome.expired => l10n.intSyncExpired,
    };
    final trouble =
        outcome == SyncOutcome.failed || outcome == SyncOutcome.expired;
    return InstrumentDisplay(
      label: l10n.intLastSync,
      figure: ranAt == 0 ? null : _time(ranAt),
      figureStyle: StrumentoText.figureBoard,
      tightFigure: true,
      lamp: trouble,
      caption: caption,
      captionAlert: trouble,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BarButton(
            key: IntegrationKeys.syncNow,
            label: l10n.setSyncNow,
            wide: true,
            onPressed: _isLoading ? null : () => _syncPocketBase(),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: BarButton(
                  key: IntegrationKeys.pushAll,
                  label: l10n.setPushEverything,
                  tone: BarButtonTone.secondary,
                  wide: true,
                  onPressed: _isLoading
                      ? null
                      : () => _syncPocketBase(full: true, pull: false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: BarButton(
                  key: IntegrationKeys.pullAll,
                  label: l10n.setPullEverything,
                  tone: BarButtonTone.secondary,
                  wide: true,
                  onPressed: _isLoading
                      ? null
                      : () => _syncPocketBase(full: true, push: false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<_Item> _cloudRows(PersistenceService persistence) {
    final l10n = context.l10n;
    final url = persistence.getServerUrl();
    final sheetsLast = persistence.getSheetsLastSyncTimestamp();
    return [
      _Row(
        key: IntegrationKeys.server,
        title: l10n.setServer,
        subtitle: url.isEmpty ? l10n.setNotConfigured : url,
        onTap: _showPbServerSheet,
      ),
      if (_googleUser == null)
        _Row(
          title: l10n.setConnectDrive,
          subtitle: l10n.setConnectDriveSubtitle,
          onTap: _handleGoogleSignIn,
        )
      else ...[
        _Row(
          title: l10n.setDriveConnected,
          subtitle: _googleUser!.email,
          trailing: RoundKey(
            icon: Icons.logout,
            label: l10n.setSignOut,
            size: 34,
            tone: RoundKeyTone.light,
            onSheet: true,
            onPressed: _handleGoogleSignOut,
          ),
        ),
        _Row(
          title: l10n.intDriveBackupNow,
          onTap: _isLoading ? null : _backupToDrive,
        ),
        _Row(
          key: IntegrationKeys.driveRestore,
          title: l10n.intDriveRestore,
          onTap: _isLoading ? null : _restoreFromDrive,
        ),
        _Row(
          title: l10n.setSpreadsheet,
          subtitle: persistence.getSheetsSheetName(),
          onTap: _showSheetsConfig,
        ),
        _Row(
          title: l10n.intSheetUpdate,
          subtitle: sheetsLast == 0
              ? l10n.setNeverSynced
              : l10n.intSheetLast(_stampInSentence(sheetsLast)),
          onTap: _isLoading ? null : _syncSheets,
        ),
      ],
    ];
  }

  // ----- Banca -----

  Widget _bankNotice(PersistenceService persistence) {
    final l10n = context.l10n;
    final access = captureAccess(
      wanted: persistence.notificationSyncEnabled,
      granted: _accessOk,
    );
    return switch (access) {
      CaptureAccess.missing => InstrumentNotice(
        key: IntegrationKeys.notice,
        label: l10n.intCaptureLabel,
        lamp: true,
        title: l10n.intAccessMissing,
        body: l10n.intAccessMissingBody,
        primary: l10n.setOpenSettings,
        onPrimary: () => ref.read(notificationListenerProvider).openSettings(),
      ),
      CaptureAccess.granted => InstrumentNotice(
        key: IntegrationKeys.notice,
        label: l10n.intCaptureLabel,
        title: l10n.intAccessGranted,
        body: l10n.intAccessGrantedBody,
        secondary: l10n.setOpenSettings,
        onSecondary: () =>
            ref.read(notificationListenerProvider).openSettings(),
      ),
      CaptureAccess.idle => InstrumentNotice(
        key: IntegrationKeys.notice,
        label: l10n.intCaptureLabel,
        title: l10n.intCaptureOff,
        body: l10n.intCaptureOffBody,
      ),
    };
  }

  List<_Item> _bankRows(PersistenceService persistence) {
    final l10n = context.l10n;
    final signedIn = _googleUser != null;
    final emailOn = persistence.getEmailSyncEnabled();
    final revolutOn = persistence.getRevolutSyncEnabled() && _accessOk;
    final paypalOn = persistence.getPayPalSyncEnabled() && _accessOk;
    return [
      // Widiba reads Gmail, so it needs the Google account; Revolut and PayPal
      // read notifications and need the Android access, not a Google account.
      if (signedIn)
        _Row(
          title: l10n.intWidiba,
          subtitle: l10n.intWidibaSub,
          toggled: emailOn,
          onTap: () async {
            await persistence.setEmailSyncEnabled(!emailOn);
            await ref.read(notificationLogicProvider).updateBankSyncSchedule();
            if (mounted) setState(() {});
          },
        ),
      if (signedIn && emailOn) ...[
        _Row(
          title: l10n.setSearchWindow,
          value: l10n.setDaysCount(persistence.getEmailSyncWindowDays()),
          onTap: _pickEmailWindow,
        ),
        _Row(
          title: l10n.intReadEmails,
          onTap: _isLoading ? null : _syncEmailsNow,
        ),
      ],
      _Row(
        key: IntegrationKeys.revolut,
        title: l10n.intRevolut,
        subtitle: l10n.intRevolutSub,
        toggled: revolutOn,
        onTap: () => _toggleNotificationSync(
          isOn: persistence.getRevolutSyncEnabled,
          save: persistence.setRevolutSyncEnabled,
        ),
      ),
      _Row(
        key: IntegrationKeys.paypal,
        title: l10n.intPayPal,
        subtitle: l10n.intPayPalSub,
        toggled: paypalOn,
        onTap: () => _toggleNotificationSync(
          isOn: persistence.getPayPalSyncEnabled,
          save: persistence.setPayPalSyncEnabled,
        ),
      ),
      if (persistence.notificationSyncEnabled)
        _Row(
          key: IntegrationKeys.readNotifications,
          title: l10n.intReadNotifications,
          onTap: _isLoading ? null : _syncNotificationsNow,
        ),
      // Outside the switches: the CSV works with notification capture off, and
      // it's the only way to get movements from before it was on.
      _Row(
        title: l10n.intStatement,
        subtitle: l10n.intStatementSub,
        onTap: _isLoading ? null : _importRevolutStatement,
      ),
    ];
  }

  // ----- Backup -----

  Widget _backupDisplay(PersistenceService persistence) {
    final l10n = context.l10n;
    final error = persistence.getLastAutoBackupError();
    final last = persistence.getLastAutoBackupTimestamp();
    final state = backupState(lastMillis: last, error: error);
    return InstrumentDisplay(
      label: l10n.setLastBackup,
      figure: last == 0 ? null : _time(last),
      figureStyle: StrumentoText.figureBoard,
      tightFigure: true,
      lamp: state == BackupState.failed,
      captionAlert: state == BackupState.failed,
      caption: switch (state) {
        BackupState.never => l10n.setNeverBackedUp,
        BackupState.ok => l10n.intBackupWhen(_day(last)),
        BackupState.failed => l10n.setBackupFailed(error!),
      },
    );
  }

  List<_Item> _backupRows(PersistenceService persistence) {
    final l10n = context.l10n;
    final on = persistence.getAutoBackupEnabled();
    return [
      _Row(
        key: IntegrationKeys.autoBackup,
        title: l10n.setAutoBackupToggle,
        subtitle: l10n.intAutoBackupSub,
        toggled: on,
        onTap: () async {
          await persistence.setAutoBackupEnabled(!on);
          await ref.read(notificationLogicProvider).updateAutoBackupSchedule();
          if (mounted) setState(() {});
        },
      ),
      if (on) ...[
        _Row(
          title: l10n.intBackupTime,
          value: persistence.getAutoBackupTime(),
          onTap: _pickAutoBackupTime,
        ),
        _Row(
          title: l10n.intBackupFolder,
          subtitle: persistence.getCustomBackupPath() ?? l10n.intFolderDefault,
          onTap: _pickBackupFolder,
        ),
      ],
      _Label(l10n.intFileGroup),
      _Row(
        title: l10n.setExportBackup,
        subtitle: l10n.intExportSub,
        onTap: _isLoading ? null : _exportJson,
      ),
      _Row(
        key: IntegrationKeys.importBackup,
        title: l10n.setImportBackup,
        subtitle: l10n.intImportSub,
        onTap: _isLoading ? null : _importJson,
      ),
    ];
  }
}

/// What a tab lists: a [_Row] or a [_Label].
abstract class _Item {
  Widget draw(BuildContext context, {required bool hairline});
}

/// A row of a tab: a title, a line under it and, at the right, a value, a
/// [trailing] thing, a switch ([toggled]) or the chevron of a row that opens
/// something.
class _Row implements _Item {
  const _Row({
    this.key,
    required this.title,
    this.subtitle,
    this.value,
    this.trailing,
    this.toggled,
    this.onTap,
  });

  final Key? key;
  final String title;
  final String? subtitle;
  final String? value;
  final Widget? trailing;
  final bool? toggled;
  final VoidCallback? onTap;

  @override
  Widget draw(BuildContext context, {required bool hairline}) {
    final t = StrumentoTokens.of(context);
    return InstrumentRow(
      key: key,
      title: title,
      subtitle: subtitle,
      toggled: toggled,
      trailing:
          trailing ??
          (toggled != null
              ? InstrumentSwitch(value: toggled!, onChanged: null)
              : value != null
              ? Text(
                  value!,
                  style: StrumentoText.value.copyWith(
                    color: t.ink,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                )
              : onTap != null
              ? Icon(Icons.chevron_right, size: 22, color: t.soft)
              : null),
      onTap: onTap,
      hairline: hairline,
      vertical: toggled != null ? 11 : 8,
    );
  }
}

/// The small group name over the rows that follow.
class _Label implements _Item {
  const _Label(this.text);

  final String text;

  @override
  Widget draw(BuildContext context, {required bool hairline}) => Align(
    alignment: Alignment.centerLeft,
    child: Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 2),
      child: Text(
        text,
        style: StrumentoText.label.copyWith(
          color: StrumentoTokens.of(context).soft,
          height: 1.3,
        ),
      ),
    ),
  );
}
