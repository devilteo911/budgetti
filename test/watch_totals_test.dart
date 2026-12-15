import 'dart:ffi';

import 'package:budgetti/core/database/database.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/finance_service.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart' show NativeDatabase;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/open.dart' as sqlite3open;

// See finance_service_seed_test.dart for why the FFI loader is overridden.
void _ensureSqlite() {
  try {
    sqlite3open.open.overrideFor(
      sqlite3open.OperatingSystem.linux,
      () => DynamicLibrary.open('/lib/x86_64-linux-gnu/libsqlite3.so.0'),
    );
  } catch (_) {
    // Already overridden or not on Linux — ignore.
  }
}

/// The Movimenti summary (net, income, expenses, how many rows). With a filter that
/// matched nothing, `SUM()` over no rows is NULL: the unwrapped count threw,
/// the stream errored, and the StreamProvider kept the previous data, so the
/// summary showed the last non-empty numbers under an empty list.
void main() {
  setUpAll(_ensureSqlite);

  late AppDatabase db;
  late FinanceService service;

  Future<void> insert(
    String id,
    String account,
    double amount,
    String type, {
    double othersShare = 0,
    String? reimbursesId,
    String? toAccount,
  }) =>
      db.into(db.transactions).insert(TransactionsCompanion.insert(
            id: id,
            userId: const Value('user-a'),
            accountId: Value(account),
            amount: amount,
            description: id,
            category: 'x',
            type: Value(type),
            date: DateTime(2026, 8, 1),
            othersShare: Value(othersShare),
            reimbursesId: Value(reimbursesId),
            toAccountId: Value(toAccount),
          ));

  setUp(() {
    db = AppDatabase.forExecutor(NativeDatabase.memory());
    service = FinanceService(db, 'user-a');
  });
  tearDown(() => db.close());

  test('an empty ledger totals to zero, not an error', () async {
    expect(await service.watchTotals().first, (0.0, 0.0, 0, 0));
  });

  test('deleting every row brings the totals back to zero', () async {
    await insert('in', 'a1', 100, 'income');
    await insert('out', 'a1', -30, 'expense');
    await insert('move', 'a1', 500, 'transfer');
    expect(await service.watchTotals().first, (100.0, 30.0, 3, 1));

    await service.deleteTransactions(['in', 'out', 'move']);

    expect(await service.watchTotals().first, (0.0, 0.0, 0, 0));
  });

  test('a wallet with no rows, or only deleted ones, totals to zero', () async {
    await insert('in', 'a1', 100, 'income');
    await insert('gone', 'a2', -20, 'expense');
    await service.deleteTransactions(['gone']);

    expect(await service.watchTotals(accountId: 'a1').first, (100.0, 0.0, 1, 0));
    expect(await service.watchTotals(accountId: 'a2').first, (0.0, 0.0, 0, 0));
    expect(await service.watchTotals(accountId: 'nobody').first, (0.0, 0.0, 0, 0));
  });

  // The display's income and expenses are the owner's share, the rule of
  // `ownView` in SQL: a reimbursement is no income, a shared expense counts what
  // the others do not owe. The count is every row the list shows, a transfer
  // included; the expense count is what the search's average divides by.
  test('totals count the owner share of a shared expense, not its reimbursement',
      () async {
    await insert('dinner', 'a1', -100, 'expense', othersShare: 75);
    await insert('back', 'a1', 50, 'income', reimbursesId: 'dinner');
    // A backup-imported row: `''` is no link, so it is income.
    await insert('gift', 'a1', 30, 'income', reimbursesId: '');
    await insert('pay', 'a1', 1000, 'income');
    await insert('food', 'a1', -40, 'expense');
    await insert('move', 'a1', 500, 'transfer');

    expect(await service.watchTotals().first, (1030.0, 65.0, 6, 2));
  });

  test('a fully paid-back expense adds nothing to the spending, never less',
      () async {
    await insert('all', 'a1', -100, 'expense', othersShare: 100);
    await insert('over', 'a1', -40, 'expense', othersShare: 80);

    expect(await service.watchTotals().first, (0.0, 0.0, 2, 2));
  });

  // The filter sheet's button and the header say how many rows the list holds,
  // so the totals take the list's own account rule: a transfer belongs to both
  // of its accounts, and the incoming leg is listed under the destination.
  test('with an account chosen, the count is the list\'s, an incoming transfer too',
      () async {
    await insert('move', 'a1', -500, 'transfer', toAccount: 'a2');
    await insert('lunch', 'a2', -12, 'expense');
    await insert('other', 'a3', -9, 'expense');

    final listed = await service.getTransactions(accountId: 'a2');
    final totals = await service.watchTotals(accountId: 'a2').first;

    expect(listed.map((t) => t.id), unorderedEquals(['move', 'lunch']));
    expect(totals.$3, 2);
    // the transfer moves money between accounts: no income, no expense
    expect((totals.$1, totals.$2, totals.$4), (0.0, 12.0, 1));
  });

  test('a row retyped away from transfer is not incoming to anyone', () async {
    await insert('old', 'a1', -30, 'expense', toAccount: 'a2');

    expect((await service.watchTotals(accountId: 'a2').first).$3, 0);
    expect(await service.getTransactions(accountId: 'a2'), isEmpty);
  });

  test('the hero provider follows the ledger down to zero', () async {
    final container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      financeServiceProvider.overrideWithValue(service),
    ]);
    addTearDown(container.dispose);
    // The default period is the current month; the rows sit in August.
    container.read(transactionFiltersProvider.notifier).setDateRange(null);
    container.listen(filteredTotalsProvider, (_, __) {});

    Future<AsyncValue<FilteredTotals>> until(
      bool Function(AsyncValue<FilteredTotals> v) ok,
    ) async {
      for (var i = 0; i < 300; i++) {
        final v = container.read(filteredTotalsProvider);
        if (ok(v)) return v;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      fail('never settled: ${container.read(filteredTotalsProvider)}');
    }

    await insert('out', 'a1', -30, 'expense');
    await until((v) => v.value?.count == 1);

    await service.deleteTransactions(['out']);

    final v = await until((v) => v.hasError || v.value?.count == 0);
    expect(v.hasError, isFalse, reason: 'an errored stream keeps old data');
    expect(v.value!.expense, 0);
    expect(v.value!.count, 0);
  });

  test('the net is to the cent and never -0', () {
    // 0.1 + 0.2 is not 0.3 in binary: the difference must not read "-0,00"
    const t = FilteredTotals(
      income: 0.3,
      expense: 0.1 + 0.2,
      count: 2,
      expenseCount: 1,
    );
    expect(t.net, 0);
    expect(t.net.isNegative, isFalse);
    expect(
      const FilteredTotals(
        income: 10.004,
        expense: 3.001,
        count: 2,
        expenseCount: 1,
      ).net,
      7.0,
    );
  });
}
