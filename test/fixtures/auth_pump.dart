import 'dart:async';
import 'dart:io';

import 'package:budgetti/core/database/database.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/auth_service.dart';
import 'package:budgetti/core/services/pocketbase_sync_service.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart' show NativeDatabase;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:pocketbase/pocketbase.dart' as pb;
import 'package:shared_preferences/shared_preferences.dart';

import 'load_geist.dart';
import 'piva_form_pump.dart' show ensureSqlite;

/// Takes the sign-in: records what it was given, fails as told.
class FakeLogin implements AuthService {
  final attempts = <(String, String)>[];
  Object? failWith;
  @override
  Future<void> login(String email, String password) async {
    attempts.add((email, password));
    if (failWith != null) throw failWith!;
  }

  @override
  Future<void> adoptLocalData() async {}
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// The server's counts, or its silence.
class FakeCounts implements PocketBaseSyncClient {
  FakeCounts(this.answer);
  Map<String, int>? answer; // null = the server does not answer
  Object? failWith; // else it answers with this fault
  @override
  Future<Map<String, int>> counts() async {
    if (failWith != null) throw failWith!;
    final c = answer;
    if (c == null) throw const SocketException('no route');
    return c;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// A sync that parks until the test lets it go, saying what it has fetched.
class ScriptedSync implements PocketBaseSyncService {
  final runs = <({bool full, bool pull, bool push})>[];
  Completer<void>? gate;
  void Function(void Function(String, int) onFetched)? script;
  Object? failWith;

  @override
  Future<SyncSummary> sync({
    bool full = false,
    bool pull = true,
    bool push = true,
    void Function(String collection, int fetched)? onFetched,
  }) async {
    runs.add((full: full, pull: pull, push: push));
    if (onFetched != null) script?.call(onFetched);
    if (gate != null) await gate!.future;
    if (failWith != null) throw failWith!;
    return const SyncSummary();
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class AuthRig {
  AuthRig(
    this.prefs,
    this.db,
    this.login,
    this.server,
    this.sync,
    this.pocketbase,
  );
  final SharedPreferences prefs;
  final AppDatabase db;
  final FakeLogin login;
  final FakeCounts server;
  final ScriptedSync sync;
  final pb.PocketBase pocketbase;
}

/// [screen] on a router whose other routes are stubs, 384 dp wide like the test
/// phone, with fakes for the server, the sign-in and the sync.
Future<AuthRig> pumpAuth(
  WidgetTester tester, {
  required Widget screen,
  Locale locale = const Locale('en'),
  Brightness brightness = Brightness.light,
  String username = '',
  String serverUrl = 'http://192.168.1.10:8090',
  Map<String, int>? counts = const {'transactions': 0},
  int deviceTransactions = 0,
}) async {
  ensureSqlite();
  await loadGeist();
  SharedPreferences.setMockInitialValues({
    if (username.isNotEmpty) 'profile_username': username,
    if (serverUrl.isNotEmpty) 'pb_server_url': serverUrl,
  });
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase.forExecutor(NativeDatabase.memory());
  addTearDown(db.close);
  for (var i = 0; i < deviceTransactions; i++) {
    await db
        .into(db.transactions)
        .insert(
          TransactionsCompanion.insert(
            id: 'tx-$i',
            userId: const Value('u1'),
            amount: -1,
            description: 'x',
            category: 'Groceries',
            type: const Value('expense'),
            date: DateTime(2026, 6, 23),
          ),
        );
  }
  tester.view
    ..physicalSize = const Size(384, 853) * 2.8125
    ..devicePixelRatio = 2.8125;
  addTearDown(tester.view.reset);

  final pocketbase = pb.PocketBase(serverUrl);
  final rig = AuthRig(
    prefs,
    db,
    FakeLogin(),
    FakeCounts(counts),
    ScriptedSync(),
    pocketbase,
  );
  late final GoRouter router;
  router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => screen),
      for (final p in ['/dashboard', '/onboarding', '/sync-setup'])
        GoRoute(path: p, builder: (_, _) => Text('went to $p')),
    ],
  );
  final overrides = <Override>[
    sharedPreferencesProvider.overrideWithValue(prefs),
    databaseProvider.overrideWithValue(db),
    pocketbaseInstanceProvider.overrideWithValue(pocketbase),
    pocketbaseClientProvider.overrideWithValue(rig.server),
    pocketBaseSyncServiceProvider.overrideWithValue(rig.sync),
    authServiceProvider.overrideWithValue(rig.login),
  ];
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: overrides,
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.buildTheme(brightness: brightness),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  return rig;
}

/// The screen reads the local rows on the database, outside the test clock.
Future<void> settleAuth(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 150)),
  );
  await tester.pumpAndSettle();
}
