import 'dart:async';
import 'dart:io';

import 'package:budgetti/core/database/database.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The app and its background tasks (bank capture, PocketBase sync, backup) each
/// open the same file from their own isolate. This goes through the production
/// constructor on a real file: an in-memory database cannot be locked by another.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/path_provider');
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('budgetti_db');
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async => dir.path);
  });

  tearDown(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await dir.delete(recursive: true);
  });

  TagsCompanion tag(String id) =>
      TagsCompanion.insert(id: id, name: id, colorHex: 1);

  /// Checks the wait the app ships with, then lengthens it for the test alone.
  /// SQLite counts the sleeps it asks for, not the time that passes, and on Linux
  /// the Dart profiler (on in tests and debug builds) cuts each one to about 1 ms:
  /// 5 s are over in 65 ms. Release builds have no profiler.
  Future<void> outlastProfiler(AppDatabase db) async {
    final wait = await db.customSelect('PRAGMA busy_timeout').getSingle();
    expect(wait.data.values.single, 5000);
    await db.customStatement('PRAGMA busy_timeout = 600000');
  }

  test('a write waits for the one another connection is still making',
      () async {
    final background = AppDatabase();
    final app = AppDatabase();
    addTearDown(background.close);
    addTearDown(app.close);
    await background.into(background.tags).insert(tag('before'));
    await outlastProfiler(app);

    final writing = Completer<void>();
    final sync = background.transaction(() async {
      await background.into(background.tags).insert(tag('from the sync'));
      writing.complete();
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await writing.future;

    await app.into(app.tags).insert(tag('from the app'));
    await sync;

    final ids = [for (final t in await app.select(app.tags).get()) t.id];
    expect(ids, containsAll(['before', 'from the sync', 'from the app']));
  });

  // Approving a draft works like this: read that it is still pending, then book.
  test('so does a transaction that reads before it writes', () async {
    final background = AppDatabase();
    final app = AppDatabase();
    addTearDown(background.close);
    addTearDown(app.close);
    await background.into(background.tags).insert(tag('before'));
    await outlastProfiler(app);

    final writing = Completer<void>();
    final sync = background.transaction(() async {
      await background.into(background.tags).insert(tag('from the sync'));
      writing.complete();
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await writing.future;

    await app.transaction(() async {
      await app.select(app.tags).get();
      await app.into(app.tags).insert(tag('from the app'));
    });
    await sync;

    final ids = [for (final t in await app.select(app.tags).get()) t.id];
    expect(ids, containsAll(['before', 'from the sync', 'from the app']));
  });
}
