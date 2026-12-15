import 'package:budgetti/core/database/database.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/pocketbase_sync_service.dart';
import 'package:budgetti/core/widgets/instrument/choice_sheet.dart';
import 'package:budgetti/core/widgets/instrument/confirm_sheet.dart';
import 'package:budgetti/features/auth/sync_setup_screen.dart';
import 'package:budgetti/features/settings/integrations_screen.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/l10n/app_localizations_it.dart';
import 'package:drift/native.dart' show NativeDatabase;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixtures/integrations_pump.dart';
import 'fixtures/load_geist.dart';
import 'fixtures/piva_form_pump.dart' show ensureSqlite;

class _PbClient implements PocketBaseSyncClient {
  @override
  Future<Map<String, int>> counts() async => {'transactions': 3};
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Sync implements PocketBaseSyncService {
  @override
  Future<SyncSummary> sync({
    bool full = false,
    bool pull = true,
    bool push = true,
    void Function(String collection, int fetched)? onFetched,
  }) async => const SyncSummary();
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// A restore replaces everything on the phone, so it asks first, whichever way it
/// starts: the first tap on a Drive backup used to begin it. The question is a
/// sheet whose deed button is the dark one.
void main() {
  setUpAll(() async {
    ensureSqlite();
    await loadGeist();
  });

  for (final (tag, locale, l10n, cannotUndo) in [
    ('it', const Locale('it'), AppLocalizationsIt(), 'annullare'),
    ('en', const Locale('en'), AppLocalizationsEn(), 'cannot be undone'),
  ]) {
    /// The question is up and says the data goes, for good.
    void expectsTheQuestion(WidgetTester tester, {required String replaces}) {
      final sheet = find.byType(ConfirmSheet);
      expect(sheet, findsOneWidget);
      final said = tester
          .widgetList<Text>(
            find.descendant(of: sheet, matching: find.byType(Text)),
          )
          .map((t) => t.data)
          .join(' ');
      expect(said, contains(replaces));
      expect(said, contains(cannotUndo));
    }

    Finder inTheSheet(String text) => find.descendant(
      of: find.byType(ConfirmSheet),
      matching: find.text(text),
    );

    group('[$tag] Drive restore', () {
      late IntegrationsRig rig;

      /// The Cloud tab, signed in to Drive, after a tap on the backup.
      Future<void> tapTheBackup(WidgetTester tester) async {
        rig = await pumpIntegrations(tester, locale: locale, signedIn: true);
        await tester.tap(find.byKey(IntegrationKeys.driveRestore));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(choiceRowKey('file-1')));
        await tester.pumpAndSettle();
      }

      testWidgets('does not start until it is confirmed', (tester) async {
        await tapTheBackup(tester);

        expectsTheQuestion(
          tester,
          replaces: tag == 'it' ? 'questo telefono' : 'this phone',
        );
        expect(rig.backup.driveRestores, isEmpty);
        expect(rig.auth.adopted, 0);
      });

      testWidgets('declining leaves the data as it is', (tester) async {
        await tapTheBackup(tester);
        await tester.tap(inTheSheet(l10n.commonCancel));
        await tester.pumpAndSettle();

        expect(rig.backup.driveRestores, isEmpty);
        expect(rig.auth.adopted, 0);
        expect(find.text(l10n.setRestoreDone), findsNothing);
      });

      testWidgets('declining leaves the restore available', (tester) async {
        await tapTheBackup(tester);
        await tester.tap(inTheSheet(l10n.commonCancel));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(IntegrationKeys.driveRestore));
        await tester.pumpAndSettle();

        expect(find.text('budgetti_backup_1.json'), findsOneWidget);
      });

      testWidgets('accepting restores that backup', (tester) async {
        await tapTheBackup(tester);
        await tester.tap(inTheSheet(l10n.setRestore));
        await tester.pumpAndSettle();

        expect(rig.backup.driveRestores, ['file-1']);
        expect(rig.auth.adopted, 1);
        expect(find.text(l10n.setRestoreDone), findsOneWidget);
      });
    });

    // Two ways to choose a backup file: both ask before importing it.
    late IntegrationsRig fileRig;

    Future<void> pickInSettings(WidgetTester tester) async {
      fileRig = await pumpIntegrations(tester, locale: locale, tab: 2);
      await tester.tap(find.byKey(IntegrationKeys.importBackup));
      await tester.pumpAndSettle();
    }

    Future<void> pickOnFirstSignIn(WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase.forExecutor(NativeDatabase.memory());
      addTearDown(db.close);
      fileRig = IntegrationsRig(prefs);
      FilePicker.platform = FakePicker();
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const SyncSetupScreen()),
          GoRoute(
            path: '/onboarding',
            builder: (_, _) => const Text('onboarding'),
          ),
          GoRoute(
            path: '/dashboard',
            builder: (_, _) => const Text('dashboard'),
          ),
        ],
      );
      final overrides = <Override>[
        sharedPreferencesProvider.overrideWithValue(prefs),
        databaseProvider.overrideWithValue(db),
        pocketbaseClientProvider.overrideWithValue(_PbClient()),
        pocketBaseSyncServiceProvider.overrideWithValue(_Sync()),
        backupServiceProvider.overrideWithValue(fileRig.backup),
        authServiceProvider.overrideWithValue(fileRig.auth),
      ];
      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides,
          child: MaterialApp.router(
            routerConfig: router,
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      // The screen counts the local rows on the database, outside the test clock.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.authRestoreBackup));
      await tester.pumpAndSettle();
    }

    for (final (where, pickTheFile, replaces, deed) in [
      (
        'file import in Settings',
        pickInSettings,
        tag == 'it' ? 'dati attuali' : 'current data',
        tag == 'it' ? 'Importa' : 'Import',
      ),
      (
        'file restore on the first sign-in',
        pickOnFirstSignIn,
        tag == 'it' ? 'questo telefono' : 'this phone',
        l10n.setRestore,
      ),
    ]) {
      group('[$tag] $where', () {
        testWidgets('asks, and declining imports nothing', (tester) async {
          await pickTheFile(tester);
          expectsTheQuestion(tester, replaces: replaces);
          expect(fileRig.backup.fileImports, isEmpty);

          await tester.tap(inTheSheet(l10n.commonCancel));
          await tester.pumpAndSettle();
          expect(fileRig.backup.fileImports, isEmpty);
          expect(fileRig.auth.adopted, 0);
        });

        testWidgets('accepting imports the file', (tester) async {
          await pickTheFile(tester);
          await tester.tap(inTheSheet(deed));
          await tester.pumpAndSettle();

          expect(fileRig.backup.fileImports.map((f) => f.path), [
            '/backups/backup.json',
          ]);
          expect(fileRig.auth.adopted, 1);
        });
      });
    }
  }
}
