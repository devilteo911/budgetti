import 'dart:ffi';

import 'package:budgetti/core/database/database.dart';
import 'package:budgetti/core/finance_math.dart';
import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/models/transaction.dart' as model;
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart' show NativeDatabase;
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/open.dart' as sqlite3open;

// `flutter test` runs in the VM without sqlite3_flutter_libs' bundled native,
// so point the FFI loader at the system library (.so.0 — no -dev symlink here).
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

void main() {
  setUpAll(_ensureSqlite);

  test('seeds defaults into an empty database', () async {
    final db = AppDatabase.forExecutor(NativeDatabase.memory());
    addTearDown(db.close);

    await FinanceService(db, 'user-a').getAccounts();

    expect(await db.select(db.categories).get(), isNotEmpty);
    expect(await db.select(db.tags).get(), isNotEmpty);
    expect(await db.select(db.accounts).get(), hasLength(1));
  });

  // GLOSSARY.md: the place where money sits is an account, never a wallet.
  test('the account a new install starts with is not called a wallet', () async {
    final db = AppDatabase.forExecutor(NativeDatabase.memory());
    addTearDown(db.close);

    final accounts = await FinanceService(db, 'user-a').getAccounts();

    expect(accounts.single.name.toLowerCase(), isNot(contains('wallet')));
  });

  // The tag-pagination bug: the filter ran in memory *after* SQL LIMIT/OFFSET,
  // so a tag-filtered page came back short, hasMore flipped false, and rows
  // past the first page went missing. The filter must run in SQL.
  test('tag filter pages through every matching row', () async {
    final db = AppDatabase.forExecutor(NativeDatabase.memory());
    addTearDown(db.close);
    final service = FinanceService(db, 'user-a');
    await service.getAccounts(); // seeds the default account

    final base = DateTime(2026, 1, 1);
    for (var i = 0; i < 250; i++) {
      await service.addTransaction(model.Transaction(
        id: 't$i',
        accountId: 'user-a_main',
        amount: -10,
        date: base.add(Duration(days: i)),
        description: 'tx $i',
        category: 'Bills',
        tags: i.isEven ? ['Gift'] : ['Other'],
      ));
    }

    final page1 =
        await service.getTransactions(tags: const ['Gift'], limit: 100);
    final page2 = await service.getTransactions(
        tags: const ['Gift'], limit: 100, offset: page1.length);

    expect(page1, hasLength(100)); // a short first page used to end paging
    expect(page2, hasLength(25)); // 125 tagged rows in total
    expect(page1.every((t) => t.tags.contains('Gift')), isTrue);
  });

  test('tag filter matches whole elements, not substrings', () async {
    final db = AppDatabase.forExecutor(NativeDatabase.memory());
    addTearDown(db.close);
    final service = FinanceService(db, 'user-a');
    await service.getAccounts();

    Future<void> add(String id, List<String> tags, int day) =>
        service.addTransaction(model.Transaction(
          id: id,
          accountId: 'user-a_main',
          amount: -10,
          date: DateTime(2026, 1, day),
          description: id,
          category: 'Bills',
          tags: tags,
        ));

    await add('t0', ['Gift'], 1);
    await add('t1', ['Gifts'], 2);

    final matches =
        await service.getTransactions(tags: const ['Gift'], limit: 10);
    expect(matches, hasLength(1));
    expect(matches.single.id, 't0');
  });

  // The duplicate-defaults bug: rows existed, but under a different (or absent)
  // userId, so a per-user emptiness check seeded a second copy of every default.
  test('does not re-seed when data exists under another userId', () async {
    final db = AppDatabase.forExecutor(NativeDatabase.memory());
    addTearDown(db.close);

    await FinanceService(db, 'user-a').getAccounts();
    final before = (await db.select(db.categories).get()).length;

    await FinanceService(db, 'user-b').getAccounts();

    expect(await db.select(db.categories).get(), hasLength(before));
    expect(await db.select(db.accounts).get(), hasLength(1));
  });

  test('does not re-seed from a userId-less legacy row', () async {
    final db = AppDatabase.forExecutor(NativeDatabase.memory());
    addTearDown(db.close);

    // What the old AppDatabase seeder wrote: no userId, timestamp-based id.
    await db.into(db.categories).insert(CategoriesCompanion.insert(
          id: '1751000000Bills',
          name: 'Bills',
          iconCode: 59469,
          colorHex: 0xFF607D8B,
          type: 'expense',
        ));

    await FinanceService(db, 'user-a').getAccounts();

    expect(await db.select(db.categories).get(), hasLength(1));
    expect(await db.select(db.accounts).get(), isEmpty);
  });

  _migrationTests();

  test('does not resurrect deliberately deleted defaults', () async {
    final db = AppDatabase.forExecutor(NativeDatabase.memory());
    addTearDown(db.close);

    await FinanceService(db, 'user-a').getAccounts();
    await db.update(db.categories).write(
          const CategoriesCompanion(isDeleted: Value(true)),
        );
    final deleted = (await db.select(db.categories).get()).length;

    await FinanceService(db, 'user-a').getAccounts();

    expect(await db.select(db.categories).get(), hasLength(deleted));
  });
}

void _migrationTests() {
  // The SQL totals aggregate replaced an in-memory re-filter of the whole
  // ledger — it must classify exactly like the model does: income/expense =
  // non-transfer by sign, transfers and their exclusion counted the same way.
  test('watchTotals matches the in-memory filter over the same rows', () async {
    final db = AppDatabase.forExecutor(NativeDatabase.memory());
    addTearDown(db.close);
    final service = FinanceService(db, 'user-a');
    await service.getAccounts(); // seeds the default account

    final base = DateTime(2026, 3, 1);
    final rows = [
      (id: 't1', amount: 100.0, type: 'income', date: base, category: 'Salary', tags: <String>[]),
      (id: 't2', amount: -40.0, type: 'expense', date: base.add(const Duration(days: 1)), category: 'Food', tags: <String>['Groceries']),
      (id: 't3', amount: -60.0, type: 'expense', date: base.add(const Duration(days: 2)), category: 'Food', tags: <String>[]),
      (id: 't4', amount: 50.0, type: 'transfer', date: base.add(const Duration(days: 3)), category: '', tags: <String>[]),
      (id: 't5', amount: -10.0, type: 'expense', date: DateTime(2025, 1, 1), category: 'Food', tags: <String>[]), // outside range
      (id: 't6', amount: -20.0, type: 'expense', date: base.add(const Duration(days: 4)), category: 'Bills', tags: <String>['Groceries']),
    ];
    for (final r in rows) {
      await service.addTransaction(model.Transaction(
        id: r.id,
        accountId: 'user-a_main',
        amount: r.amount,
        date: r.date,
        description: r.id,
        category: r.category,
        type: r.type,
        tags: r.tags,
      ));
    }

    // A shared expense (the others owe 75) and the 50 that came back for it:
    // the totals read the owner's share, so t7 weighs 25 and t8 is no income.
    await service.addTransaction(model.Transaction(
      id: 't7',
      accountId: 'user-a_main',
      amount: -100,
      date: base.add(const Duration(days: 5)),
      description: 't7',
      category: 'Food',
      tags: ['Groceries'],
      othersShare: 75,
    ));
    await service.addTransaction(model.Transaction(
      id: 't8',
      accountId: 'user-a_main',
      amount: 50,
      date: base.add(const Duration(days: 6)),
      description: 't8',
      category: 'Food',
      type: 'income',
      tags: ['Groceries'],
      reimbursesId: 't7',
    ));

    Future<(double, double, int)> totals() async {
      final list = await service
          .watchTotals(
            startDate: DateTime(2026, 1, 1),
            endDate: DateTime(2026, 12, 31, 23, 59, 59, 999),
            categories: ['Food', 'Bills'],
            tags: ['Groceries'],
          )
          .first;
      return list;
    }

    final (income, expense, count) = await totals();
    // Only t2, t6, t7 and t8 match (in-range, category, tag); the transfer never
    // counts. t7 is 25 of spending, t8 a reimbursement: no income, still a row.
    expect(income, 0.0);
    expect(expense, 85.0);
    expect(count, 4);

    // Unfiltered totals: t1+t2+t3+t6+t7+t8 count, t5 is out of range, transfer
    // t4 excluded from income/expense but… transfers are skipped entirely by the
    // old in-memory loop, so count must skip them too.
    final (allIncome, allExpense, allCount) =
        await service.watchTotals(startDate: DateTime(2026, 1, 1)).first;
    expect(allIncome, 100.0);
    expect(allExpense, 145.0);
    expect(allCount, 6);

    // The same figures from the model: `ownView` + isIncome/isExpense over the
    // very rows the list shows (the count is a count of those raw rows).
    (double, double, int) fromModel(List<model.Transaction> listed) {
      final view = ownView(listed);
      return (
        view.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount),
        view.where((t) => t.isExpense).fold(0.0, (s, t) => s - t.amount),
        listed.where((t) => t.type != 'transfer').length,
      );
    }

    final listed = await service
        .watchTransactions(
          startDate: DateTime(2026, 1, 1),
          endDate: DateTime(2026, 12, 31, 23, 59, 59, 999),
          categories: ['Food', 'Bills'],
          tags: ['Groceries'],
        )
        .first;
    final (mIncome, mExpense, mCount) = fromModel(listed);
    expect(income, closeTo(mIncome, 0.001));
    expect(expense, closeTo(mExpense, 0.001));
    expect(count, mCount);

    final all = await service.watchTransactions(startDate: DateTime(2026, 1, 1)).first;
    final (mAllIncome, mAllExpense, mAllCount) = fromModel(all);
    expect(allIncome, closeTo(mAllIncome, 0.001));
    expect(allExpense, closeTo(mAllExpense, 0.001));
    expect(allCount, mAllCount);
  });

  test('watchInstallmentRelevant returns linked rows and unlinked expenses',
      () async {
    final db = AppDatabase.forExecutor(NativeDatabase.memory());
    addTearDown(db.close);
    final service = FinanceService(db, 'user-a');
    await service.getAccounts();

    final base = DateTime(2026, 3, 1);
    await service.addTransaction(model.Transaction(
      id: 'linked',
      accountId: 'user-a_main',
      amount: -100,
      date: base,
      description: 'rate',
      category: 'Shopping',
      installmentId: 'plan1',
    ));
    await service.addTransaction(model.Transaction(
      id: 'unlinked-expense',
      accountId: 'user-a_main',
      amount: -10,
      date: base,
      description: 'coffee',
      category: 'Food',
    ));
    await service.addTransaction(model.Transaction(
      id: 'income',
      accountId: 'user-a_main',
      amount: 50,
      date: base,
      description: 'salary',
      category: 'Salary',
      type: 'income',
    ));

    final rows = await service.watchInstallmentRelevant().first;
    expect(rows.map((t) => t.id),
        unorderedEquals(['linked', 'unlinked-expense']));
  });

  // The candidate list classified by stored type ('expense'), so the legacy
  // +11.95 booked as an expense showed up as a payment to attach, and a real
  // outgoing row typed 'income' never did. The sign decides, transfers never.
  test('watchInstallmentRelevant classifies unlinked rows by sign, not type',
      () async {
    final db = AppDatabase.forExecutor(NativeDatabase.memory());
    addTearDown(db.close);
    final service = FinanceService(db, 'user-a');
    await service.getAccounts();

    Future<void> add(String id, double amount, String type,
            {String? plan}) =>
        service.addTransaction(model.Transaction(
          id: id,
          accountId: 'user-a_main',
          amount: amount,
          date: DateTime(2026, 3, 1),
          description: id,
          category: 'x',
          type: type,
          installmentId: plan,
        ));
    await add('real-expense', -10, 'expense');
    await add('income-typed-outgoing', -5, 'income');
    await add('positive-expense', 11.95, 'expense');
    await add('transfer', 500, 'transfer');
    await add('linked-income-typed', 30, 'income', plan: 'plan1');

    final rows = await service.watchInstallmentRelevant().first;

    expect(
      rows.map((t) => t.id),
      unorderedEquals(
          ['real-expense', 'income-typed-outgoing', 'linked-income-typed']),
    );
  });

  // `receivable` sums every reimbursement of an expense, and an old dinner can
  // still be owed: the shared rows come with no date window and their raw
  // amounts (the own view would show 25 and drop the 50).
  test('watchShareRelevant emits an old shared expense and its reimbursement, raw',
      () async {
    final db = AppDatabase.forExecutor(NativeDatabase.memory());
    addTearDown(db.close);
    final service = FinanceService(db, 'user-a');
    await service.getAccounts();

    final now = DateTime.now();
    final dinnerDay = DateTime(now.year, now.month - 14, 10);
    await service.addTransaction(model.Transaction(
      id: 'dinner',
      accountId: 'user-a_main',
      amount: -100,
      date: dinnerDay,
      description: 'dinner',
      category: 'Eating out',
      othersShare: 75,
    ));
    await service.addTransaction(model.Transaction(
      id: 'back',
      accountId: 'user-a_main',
      amount: 50,
      date: DateTime(now.year, now.month - 1, 5),
      description: 'back',
      category: 'Eating out',
      type: 'income',
      reimbursesId: 'dinner',
    ));

    // The 12-month window the dashboard providers use misses the dinner.
    final windowed = await service
        .watchTransactions(startDate: DateTime(now.year, now.month - 11, 1))
        .first;
    expect(windowed.map((t) => t.id), ['back']);

    final rows = await service.watchShareRelevant().first;
    expect(rows.map((t) => t.id), ['back', 'dinner'], reason: 'newest first');
    expect(rows.map((t) => t.amount), [50.0, -100.0]);
    expect(rows.last.othersShare, 75.0);
    expect(rows.first.reimbursesId, 'dinner');
  });

  test('watchShareRelevant emits a reimbursement whose expense is not there',
      () async {
    final db = AppDatabase.forExecutor(NativeDatabase.memory());
    addTearDown(db.close);
    final service = FinanceService(db, 'user-a');
    await service.getAccounts();

    await service.addTransaction(model.Transaction(
      id: 'orphan',
      accountId: 'user-a_main',
      amount: 20,
      date: DateTime(2026, 3, 1),
      description: 'orphan',
      category: 'x',
      type: 'income',
      reimbursesId: 'gone',
    ));

    final rows = await service.watchShareRelevant().first;
    expect(rows.map((t) => t.id), ['orphan']);
  });

  test('watchShareRelevant leaves out plain rows, deleted ones and other users',
      () async {
    final db = AppDatabase.forExecutor(NativeDatabase.memory());
    addTearDown(db.close);
    final service = FinanceService(db, 'user-a');
    await service.getAccounts();

    Future<void> add(
      FinanceService s,
      String id,
      double amount,
      String type, {
      double othersShare = 0,
      String? reimbursesId,
    }) =>
        s.addTransaction(model.Transaction(
          id: id,
          accountId: 'user-a_main',
          amount: amount,
          date: DateTime(2026, 3, 1),
          description: id,
          category: 'x',
          type: type,
          othersShare: othersShare,
          reimbursesId: reimbursesId,
        ));
    await add(service, 'plain-expense', -10, 'expense');
    await add(service, 'plain-income', 50, 'income');
    await add(service, 'gone-dinner', -100, 'expense', othersShare: 75);
    await service.deleteTransactions(['gone-dinner']);
    await add(FinanceService(db, 'user-b'), 'theirs', -100, 'expense',
        othersShare: 75);
    // A backup-imported income carries `''`, which is no link.
    await db.into(db.transactions).insert(TransactionsCompanion.insert(
          id: 'empty-link',
          userId: const Value('user-a'),
          amount: 30,
          description: 'empty-link',
          category: 'x',
          type: const Value('income'),
          date: DateTime(2026, 3, 1),
          reimbursesId: const Value(''),
        ));
    await add(service, 'kept', -100, 'expense', othersShare: 75);

    final rows = await service.watchShareRelevant().first;
    expect(rows.map((t) => t.id), ['kept']);
  });

  // A wallet's view filtered on accountId only, so the top-up that arrived in
  // Revolut (accountId = Widiba, toAccountId = Revolut) was missing from its
  // own history while still counting in its balance.
  test('a wallet view lists the transfers arriving in it, live and one-shot',
      () async {
    final db = AppDatabase.forExecutor(NativeDatabase.memory());
    addTearDown(db.close);
    for (final id in ['widiba', 'revolut']) {
      await db.into(db.accounts).insert(AccountsCompanion.insert(
            id: id,
            userId: const Value('user-a'),
            name: id,
          ));
    }
    Future<void> insert(String id, String from, String? to, String type) =>
        db.into(db.transactions).insert(TransactionsCompanion.insert(
              id: id,
              userId: const Value('user-a'),
              accountId: Value(from),
              toAccountId: Value(to),
              amount: type == 'transfer' ? 100 : -12,
              description: id,
              category: 'x',
              type: Value(type),
              date: DateTime(2026, 6, 23),
            ));
    await insert('topup', 'widiba', 'revolut', 'transfer');
    // Moved no money into Revolut: retyped by the old category chip.
    await insert('retyped', 'widiba', 'revolut', 'income');
    await insert('conad', 'revolut', null, 'expense');
    await insert('rent', 'widiba', null, 'expense');
    final service = FinanceService(db, 'user-a');

    final revolut = await service.getTransactions(accountId: 'revolut');
    expect(revolut.map((t) => t.id), unorderedEquals(['topup', 'conad']));

    final widiba = await service.getTransactions(accountId: 'widiba');
    expect(widiba.map((t) => t.id),
        unorderedEquals(['topup', 'retyped', 'rent']));

    final live = await service.watchTransactions(accountId: 'revolut').first;
    expect(live.map((t) => t.id), unorderedEquals(['topup', 'conad']));
  });
}
