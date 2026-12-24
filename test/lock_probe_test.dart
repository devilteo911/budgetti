// TEMPORARY: diagnosis of the lock tests failing in CI only. Not to be merged.
// ignore_for_file: avoid_print
import 'dart:io';

import 'package:budgetti/core/database/database.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<void> probe(String name, AppDatabase Function(File) open,
      {bool openFirst = false, bool viaTransaction = false}) async {
    final dir = await Directory.systemTemp.createTemp('lock_probe');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (_) async => dir.path);
    final file = File('${dir.path}/db.sqlite');
    final a = open(file), b = open(file);
    TagsCompanion tag(String id) =>
        TagsCompanion.insert(id: id, name: id, colorHex: 1);
    Future<Object?> pragma(AppDatabase d, String p) async =>
        (await d.customSelect('PRAGMA $p').get()).map((r) => r.data).toList();

    await a.into(a.tags).insert(tag('before'));
    if (openFirst) await pragma(b, 'user_version');
    final held = Stopwatch();
    late Future<void> tx;
    var inserted = false;
    tx = a.transaction(() async {
      await a.into(a.tags).insert(tag('a'));
      inserted = true;
      held.start();
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    while (!inserted) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    final w = Stopwatch()..start();
    String outcome;
    try {
      if (viaTransaction) {
        await b.transaction(() => b.into(b.tags).insert(tag('b')));
      } else {
        await b.into(b.tags).insert(tag('b'));
      }
      outcome = 'ok';
    } catch (e) {
      outcome = 'FAILED ${'$e'.split('\n').first}';
    }
    print('PROBE $name: $outcome after ${w.elapsedMilliseconds} ms '
        '(held ${held.elapsedMilliseconds} ms)');
    await tx;
    print('PROBE $name: b busy_timeout=${await pragma(b, 'busy_timeout')} '
        'a=${await pragma(a, 'busy_timeout')} '
        'journal=${await pragma(b, 'journal_mode')} '
        'files=${await pragma(b, 'database_list')}');
    await a.close();
    await b.close();
    await dir.delete(recursive: true);
  }

  AppDatabase explicit(File f) => AppDatabase.forExecutor(
      NativeDatabase.createInBackground(f,
          setup: (db) => db.execute('PRAGMA busy_timeout = 5000')));

  test('probe', () async {
    print('PROBE dart ${Platform.version} cpus ${Platform.numberOfProcessors}');
    print('PROBE sqlite ${sqlite3.version}');
    final db = sqlite3.openInMemory();
    print('PROBE options ${db.select('PRAGMA compile_options').rows.map((r) => r.first).join(' ')}');
    db.dispose();
    if (Platform.isLinux) {
      final libs = File('/proc/self/maps')
          .readAsLinesSync()
          .where((l) => l.contains('sqlite'))
          .map((l) => l.split(' ').last)
          .toSet();
      print('PROBE libs $libs');
    }
    await probe('production', (_) => AppDatabase());
    await probe('production, opened first', (_) => AppDatabase(),
        openFirst: true);
    await probe('production, transaction', (_) => AppDatabase(),
        viaTransaction: true);
    await probe('explicit file', explicit);
    await probe('explicit file, opened first', explicit, openFirst: true);
  }, timeout: const Timeout(Duration(minutes: 1)));
}
