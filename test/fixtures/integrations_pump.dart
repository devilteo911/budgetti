import 'dart:io';

import 'package:budgetti/core/database/database.dart' show PendingTransaction;
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/auth_service.dart';
import 'package:budgetti/core/services/backup_service.dart';
import 'package:budgetti/core/services/bank_sync_service.dart';
import 'package:budgetti/core/services/google_auth_service.dart';
import 'package:budgetti/core/services/google_drive_service.dart';
import 'package:budgetti/core/services/notification_listener_service.dart';
import 'package:budgetti/core/services/notification_logic.dart';
import 'package:budgetti/core/services/pocketbase_sync_service.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/widgets/instrument/segments.dart';
import 'package:budgetti/features/settings/integrations_screen.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:shared_preferences/shared_preferences.dart';

class _Account implements GoogleSignInAccount {
  @override
  String get email => 'owner@example.com';
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class FakeGoogle implements GoogleAuthService {
  FakeGoogle({this.signedIn = false});
  final bool signedIn;
  @override
  GoogleSignInAccount? get currentUser => signedIn ? _Account() : null;
  @override
  Stream<GoogleSignInAccount?> get onCurrentUserChanged => const Stream.empty();
  @override
  Future<GoogleSignInAccount?> signInSilently() async => null;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class FakeDrive implements GoogleDriveService {
  @override
  Future<List<drive.File>> listBackups() async => [
    drive.File(id: 'file-1', name: 'budgetti_backup_1.json'),
  ];
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// Records what the screen asked it to replace the data with.
class FakeBackup implements BackupService {
  final driveRestores = <String>[];
  final fileImports = <File>[];
  @override
  Future<void> restoreFromDrive(String fileId) async =>
      driveRestores.add(fileId);
  @override
  Future<void> importDatabase(File file) async => fileImports.add(file);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class FakeAuth implements AuthService {
  int adopted = 0;
  @override
  Future<void> adoptLocalData() async => adopted++;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class FakeListener implements NotificationListenerService {
  bool access = false;
  int opened = 0;
  @override
  Future<bool> isAccessEnabled() async => access;
  @override
  Future<void> openSettings() async => opened++;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// Counts the "read now" drains (nothing new in either buffer) and the
/// statements it was asked to file, answering [statementResult].
class FakeBank implements BankSyncService {
  int drains = 0;
  int statementImports = 0;
  RevolutImportResult statementResult = const RevolutImportResult(
    drafts: [],
    duplicates: 0,
    unreadable: 0,
  );

  @override
  Future<RevolutImportResult> importStatement(String csv) async {
    statementImports++;
    return statementResult;
  }

  @override
  Future<List<PendingTransaction>> syncNotifications() async {
    drains++;
    return const [];
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// Records the direction of every run it was asked for.
class FakeSync implements PocketBaseSyncService {
  final runs = <({bool full, bool pull, bool push})>[];
  @override
  Future<SyncSummary> sync({
    bool full = false,
    bool pull = true,
    bool push = true,
    void Function(String collection, int fetched)? onFetched,
  }) async {
    runs.add((full: full, pull: pull, push: push));
    return const SyncSummary();
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class FakeLogic implements NotificationLogic {
  @override
  Future<void> updateBankSyncSchedule() async {}
  @override
  Future<void> updateAutoBackupSchedule() async {}
  @override
  Future<void> updatePocketBaseSyncSchedule() async {}
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// Hands back one backup file without opening the system picker.
class FakePicker extends FilePicker {
  FakePicker([this.path = '/backups/backup.json']);

  final String path;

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
  }) async => FilePickerResult([
    PlatformFile(name: path.split('/').last, size: 0, path: path),
  ]);
}

/// The fakes of an *Integrazioni* screen on the test phone, and the prefs it ran on.
class IntegrationsRig {
  IntegrationsRig(this.prefs);

  final SharedPreferences prefs;
  final listener = FakeListener();
  final bank = FakeBank();
  final backup = FakeBackup();
  final auth = FakeAuth();
  final sync = FakeSync();
}

/// *Integrazioni* on the test phone (384 × 853 dp at 2.8125). [prefs] is what the
/// phone had stored; [tab] 0 Cloud, 1 Banca, 2 Backup is the one opened.
Future<IntegrationsRig> pumpIntegrations(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  bool access = false,
  bool signedIn = false,
  Map<String, Object> prefs = const {},
  int tab = 0,
  String pick = '/backups/backup.json',
  List<Override> overrides = const [],
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final rig = IntegrationsRig(await SharedPreferences.getInstance());
  rig.listener.access = access;
  FilePicker.platform = FakePicker(pick);
  tester.view
    ..physicalSize = const Size(384, 853) * 2.8125
    ..devicePixelRatio = 2.8125;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(rig.prefs),
        notificationListenerProvider.overrideWithValue(rig.listener),
        bankSyncServiceProvider.overrideWithValue(rig.bank),
        notificationLogicProvider.overrideWithValue(FakeLogic()),
        googleAuthServiceProvider.overrideWithValue(
          FakeGoogle(signedIn: signedIn),
        ),
        googleDriveServiceProvider.overrideWithValue(FakeDrive()),
        backupServiceProvider.overrideWithValue(rig.backup),
        authServiceProvider.overrideWithValue(rig.auth),
        pocketBaseSyncServiceProvider.overrideWithValue(rig.sync),
        ...overrides,
      ],
      child: MaterialApp.router(
        theme: AppTheme.buildTheme(brightness: Brightness.light),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          routes: [
            GoRoute(path: '/', builder: (_, _) => const IntegrationsScreen()),
            GoRoute(
              path: '/review-inbox',
              builder: (_, _) => const Text('the inbox'),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (tab != 0) await openTab(tester, tab);
  return rig;
}

Future<void> openTab(WidgetTester tester, int tab) async {
  await tester.tap(find.byKey(InstrumentSegments.hitKey(tab)));
  await tester.pumpAndSettle();
}
