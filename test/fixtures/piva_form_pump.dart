import 'dart:async' show Completer;
import 'dart:ffi' show DynamicLibrary;

import 'package:budgetti/core/database/database.dart' show AppDatabase;
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/models/category.dart';
import 'package:budgetti/models/piva.dart'
    show PivaProfileData, PivaProfileInput;
import 'package:drift/native.dart' show NativeDatabase;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:sqlite3/open.dart' as sqlite3open;

/// See finance_service_seed_test.dart for why the FFI loader is overridden.
void ensureSqlite() {
  try {
    sqlite3open.open.overrideFor(
      sqlite3open.OperatingSystem.linux,
      () => DynamicLibrary.open('/lib/x86_64-linux-gnu/libsqlite3.so.0'),
    );
  } catch (_) {
    // Already overridden or not on Linux — ignore.
  }
}

/// What a deadline write carried.
typedef FormSaved = ({
  String? id,
  String key,
  String kind,
  String label,
  DateTime? dueDate,
  double amount,
  DateTime? paidDate,
  String note,
});

/// The real service over an in-memory database, recording the writes the Partita
/// IVA forms ask for. [fail] makes them throw, as a full disk would; [gate] holds
/// a profile write until it completes, so a write can be in flight while the test
/// acts.
class FormFinance extends FinanceService {
  FormFinance(super.db, super.userId, {this.fail = false, this.gate});

  final bool fail;
  final Completer<void>? gate;
  final saved = <FormSaved>[];
  final deleted = <String>[];
  int saves = 0;

  @override
  Future<void> savePivaPayment({
    String? id,
    required String key,
    required String kind,
    required String label,
    required DateTime? dueDate,
    required double amount,
    DateTime? paidDate,
    String note = '',
  }) async {
    saved.add((
      id: id,
      key: key,
      kind: kind,
      label: label,
      dueDate: dueDate,
      amount: amount,
      paidDate: paidDate,
      note: note,
    ));
    if (fail) throw StateError('disk full');
    await super.savePivaPayment(
      id: id,
      key: key,
      kind: kind,
      label: label,
      dueDate: dueDate,
      amount: amount,
      paidDate: paidDate,
      note: note,
    );
  }

  @override
  Future<void> deletePivaPayment(String id) async {
    deleted.add(id);
    if (fail) throw StateError('disk full');
    await super.deletePivaPayment(id);
  }

  @override
  Future<void> savePivaProfile(PivaProfileInput input) async {
    saves++;
    await gate?.future;
    if (fail) throw StateError('disk full');
    await super.savePivaProfile(input);
  }
}

Category formCategory(String name, String type) => Category(
  id: 'cat_$name',
  userId: 'u',
  name: name,
  iconCode: 0,
  colorHex: 0,
  type: type,
);

/// A Partita IVA form screen on the test phone (384 × 853 dp at 2.8125, the
/// phone's density) over an in-memory database, pushed onto a base route so a
/// save pops back to something. [build] makes the screen. [stored] is saved
/// first and handed to [build] as the profile a screen reads.
Future<({AppDatabase db, FormFinance finance, NavigatorState navigator})>
pumpPivaForm(
  WidgetTester tester, {
  required Widget Function(PivaProfileData? stored) build,
  PivaProfileInput? stored,
  Locale locale = const Locale('en'),
  bool fail = false,
  Completer<void>? gate,
  Size size = const Size(384, 853),
}) async {
  final db = AppDatabase.forExecutor(NativeDatabase.memory());
  addTearDown(db.close);
  final finance = FormFinance(db, 'u', fail: fail, gate: gate);
  tester.view
    ..physicalSize = size * 2.8125
    ..devicePixelRatio = 2.8125;
  addTearDown(tester.view.reset);

  PivaProfileData? existing;
  if (stored != null) {
    final plain = FinanceService(db, 'u');
    existing = await tester.runAsync<PivaProfileData?>(() async {
      await plain.savePivaProfile(stored);
      return plain.getPivaProfile();
    });
  }

  final key = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    ProviderScope(
      // Riverpod retries a failed read, showing it as loading again meanwhile
      retry: (_, _) => null,
      overrides: [
        financeServiceProvider.overrideWithValue(finance),
        currencyProvider.overrideWithValue(
          NumberFormat.simpleCurrency(
            name: 'EUR',
            locale: locale.languageCode == 'it' ? 'it_IT' : 'en_US',
          ),
        ),
        categoriesProvider.overrideWith(
          (ref) => Stream.value([
            formCategory('Dining', 'expense'),
            formCategory('Freelance', 'income'),
            formCategory('Salary', 'income'),
          ]),
        ),
        pivaTransactionsProvider.overrideWith((ref) => Stream.value(const [])),
        pivaLedgerStartProvider.overrideWith(
          (ref) => Stream.value(DateTime(2025, 3, 1, 12)),
        ),
      ],
      child: MaterialApp(
        navigatorKey: key,
        theme: AppTheme.buildTheme(brightness: Brightness.light),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: Center(child: Text('base'))),
      ),
    ),
  );
  await tester.pumpAndSettle();
  key.currentState!.push(
    MaterialPageRoute<void>(builder: (_) => build(existing)),
  );
  await tester.pumpAndSettle();
  return (db: db, finance: finance, navigator: key.currentState!);
}
