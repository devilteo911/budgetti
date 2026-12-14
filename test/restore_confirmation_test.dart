import 'dart:ffi' show DynamicLibrary;
import 'dart:io';

import 'package:budgetti/core/database/database.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/auth_service.dart';
import 'package:budgetti/core/services/backup_service.dart';
import 'package:budgetti/core/services/google_auth_service.dart';
import 'package:budgetti/core/services/google_drive_service.dart';
import 'package:budgetti/core/services/notification_listener_service.dart';
import 'package:budgetti/core/services/pocketbase_sync_service.dart';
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
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/open.dart' as sqlite3open;

class _Account implements GoogleSignInAccount {
  @override
  String get email => 'owner@example.com';
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Google implements GoogleAuthService {
  @override
  GoogleSignInAccount? get currentUser => _Account();
  @override
  Stream<GoogleSignInAccount?> get onCurrentUserChanged => const Stream.empty();
  @override
  Future<GoogleSignInAccount?> signInSilently() async => null;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _NoGoogle implements GoogleAuthService {
  @override
  GoogleSignInAccount? get currentUser => null;
  @override
  Stream<GoogleSignInAccount?> get onCurrentUserChanged => const Stream.empty();
  @override
  Future<GoogleSignInAccount?> signInSilently() async => null;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Drive implements GoogleDriveService {
  @override
  Future<List<drive.File>> listBackups() async =>
      [drive.File(id: 'file-1', name: 'budgetti_backup_1.json')];
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// Records what the screen asked it to replace the data with.
class _Backup implements BackupService {
  final driveRestores = <String>[];
  final fileImports = <File>[];
  @override
  Future<void> restoreFromDrive(String fileId) async => driveRestores.add(fileId);
  @override
  Future<void> importDatabase(File file) async => fileImports.add(file);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Auth implements AuthService {
  int adopted = 0;
  @override
  Future<void> adoptLocalData() async => adopted++;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Listener implements NotificationListenerService {
  @override
  Future<bool> isAccessEnabled() async => false;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}


/// Hands back one backup file without opening the system picker.
class _Picker extends FilePicker {
  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    // ignore: deprecated_member_use
    bool allowCompression = false,
    int compressionQuality = 0,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async =>
      FilePickerResult([PlatformFile(name: 'backup.json', size: 0, path: '/backups/backup.json')]);
}

class _PbClient implements PocketBaseSyncClient {
  @override
  Future<Map<String, int>> counts() async => {'transactions': 3};
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Sync implements PocketBaseSyncService {
  @override
  Future<SyncSummary> sync({bool full = false, bool pull = true, bool push = true}) async =>
      const SyncSummary();
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

// `flutter test` runs in the VM without sqlite3_flutter_libs' bundled native,
// so point the FFI loader at the system library (.so.0 — no -dev symlink here).
void _ensureSqlite() {
  try {
    sqlite3open.open.overrideFor(
      sqlite3open.OperatingSystem.linux,
      () => DynamicLibrary.open('/lib/x86_64-linux-gnu/libsqlite3.so.0'),
    );
  } catch (_) {}
}

/// A restore replaces everything on the phone, so it asks first, whichever way it
/// starts: the first tap on a Drive backup used to begin it.
void main() {
  setUpAll(_ensureSqlite);

  for (final (tag, locale, l10n, replaces, cannotUndo) in [
    ('it', const Locale('it'), AppLocalizationsIt(), 'questo telefono', 'annullare'),
    ('en', const Locale('en'), AppLocalizationsEn(), 'this phone', 'cannot be undone'),
  ]) {
    late _Backup backup;
    late _Auth auth;

    Future<void> small(WidgetTester tester, {double height = 4000}) async {
      tester.view.physicalSize = Size(1080, height);
      tester.view.devicePixelRatio = 3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    }

    /// The question is up and says what goes: the data on this phone, for good.
    void expectsTheQuestion(WidgetTester tester) {
      final dialog = find.byType(AlertDialog);
      expect(dialog, findsOneWidget);
      final said = tester
          .widgetList<Text>(find.descendant(of: dialog, matching: find.byType(Text)))
          .map((t) => t.data)
          .join(' ');
      expect(said, contains(replaces));
      expect(said, contains(cannotUndo));
    }

    Widget app(List<Override> overrides, {Widget? home, GoRouter? router}) => ProviderScope(
          overrides: overrides,
          child: router == null
              ? MaterialApp(
                  locale: locale,
                  localizationsDelegates: AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  home: home,
                )
              : MaterialApp.router(
                  routerConfig: router,
                  locale: locale,
                  localizationsDelegates: AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                ),
        );

    group('[$tag] Drive restore', () {
      /// The Integrations screen, signed in to Drive, after a tap on the backup.
      Future<void> tapTheBackup(WidgetTester tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        backup = _Backup();
        auth = _Auth();
        await small(tester);
        await tester.pumpWidget(app([
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationListenerProvider.overrideWithValue(_Listener()),
          googleAuthServiceProvider.overrideWithValue(_Google()),
          googleDriveServiceProvider.overrideWithValue(_Drive()),
          backupServiceProvider.overrideWithValue(backup),
          authServiceProvider.overrideWithValue(auth),
        ], home: const IntegrationsScreen()));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.setRestoreFromBackup));
        await tester.pumpAndSettle();
        await tester.tap(find.text('budgetti_backup_1.json'));
        await tester.pumpAndSettle();
      }

      testWidgets('does not start until it is confirmed', (tester) async {
        await tapTheBackup(tester);

        expectsTheQuestion(tester);
        expect(backup.driveRestores, isEmpty);
        expect(auth.adopted, 0);
      });

      testWidgets('declining leaves the data as it is', (tester) async {
        await tapTheBackup(tester);
        await tester.tap(find.text(l10n.commonCancel));
        await tester.pumpAndSettle();

        expect(backup.driveRestores, isEmpty);
        expect(auth.adopted, 0);
        expect(find.text(l10n.setRestoreDone), findsNothing);
      });

      testWidgets('accepting restores that backup', (tester) async {
        await tapTheBackup(tester);
        await tester.tap(find.text(l10n.setRestore));
        await tester.pumpAndSettle();

        expect(backup.driveRestores, ['file-1']);
        expect(auth.adopted, 1);
        expect(find.text(l10n.setRestoreDone), findsOneWidget);
      });
    });

    group('[$tag] file import in Settings', () {
      Future<void> pickTheFile(WidgetTester tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        backup = _Backup();
        auth = _Auth();
        FilePicker.platform = _Picker();
        await small(tester);
        await tester.pumpWidget(app([
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationListenerProvider.overrideWithValue(_Listener()),
          googleAuthServiceProvider.overrideWithValue(_NoGoogle()),
          backupServiceProvider.overrideWithValue(backup),
          authServiceProvider.overrideWithValue(auth),
        ], home: const IntegrationsScreen()));
        await tester.pumpAndSettle();
        // The list builds its rows lazily: scroll the tile into being.
        await tester.scrollUntilVisible(find.text(l10n.setImportBackup), 300);
        await tester.ensureVisible(find.text(l10n.setImportBackup));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.setImportBackup));
        await tester.pumpAndSettle();
      }

      testWidgets('asks, and declining imports nothing', (tester) async {
        await pickTheFile(tester);
        expectsTheQuestion(tester);
        expect(backup.fileImports, isEmpty);

        await tester.tap(find.text(l10n.commonCancel));
        await tester.pumpAndSettle();
        expect(backup.fileImports, isEmpty);
        expect(auth.adopted, 0);
      });

      testWidgets('accepting imports the file', (tester) async {
        await pickTheFile(tester);
        await tester.tap(find.text(l10n.setRestore));
        await tester.pumpAndSettle();

        expect(backup.fileImports.map((f) => f.path), ['/backups/backup.json']);
        expect(auth.adopted, 1);
      });
    });

    group('[$tag] file restore on the first sign-in', () {
      Future<void> pickTheFile(WidgetTester tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final db = AppDatabase.forExecutor(NativeDatabase.memory());
        addTearDown(db.close);
        backup = _Backup();
        auth = _Auth();
        FilePicker.platform = _Picker();
        await small(tester, height: 2400);
        final router = GoRouter(routes: [
          GoRoute(path: '/', builder: (_, __) => const SyncSetupScreen()),
          GoRoute(path: '/onboarding', builder: (_, __) => const Text('onboarding')),
          GoRoute(path: '/dashboard', builder: (_, __) => const Text('dashboard')),
        ]);
        await tester.pumpWidget(app([
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
          pocketbaseClientProvider.overrideWithValue(_PbClient()),
          pocketBaseSyncServiceProvider.overrideWithValue(_Sync()),
          backupServiceProvider.overrideWithValue(backup),
          authServiceProvider.overrideWithValue(auth),
        ], router: router));
        // The screen counts the local rows on the database, outside the test clock.
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.authRestoreBackup));
        await tester.pumpAndSettle();
      }

      testWidgets('asks, and declining imports nothing', (tester) async {
        await pickTheFile(tester);
        expectsTheQuestion(tester);
        expect(backup.fileImports, isEmpty);

        await tester.tap(find.text(l10n.commonCancel));
        await tester.pumpAndSettle();
        expect(backup.fileImports, isEmpty);
        expect(auth.adopted, 0);
      });

      testWidgets('accepting imports the file', (tester) async {
        await pickTheFile(tester);
        await tester.tap(find.text(l10n.setRestore));
        await tester.pumpAndSettle();

        expect(backup.fileImports.map((f) => f.path), ['/backups/backup.json']);
        expect(auth.adopted, 1);
      });
    });
  }
}
