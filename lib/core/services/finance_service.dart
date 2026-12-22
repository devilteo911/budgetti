import 'dart:async';

import 'package:flutter/material.dart';
import 'package:budgetti/core/database/database.dart';
import 'package:budgetti/core/finance_math.dart';
import 'package:budgetti/core/services/color_slots.dart';
import 'package:budgetti/core/services/sheets_sync_service.dart';
import 'package:budgetti/models/account.dart' as model_account;
import 'package:budgetti/models/category.dart' as model;
import 'package:budgetti/models/transaction.dart' as model_txn;
import 'package:budgetti/models/tag.dart' as model_tag;
import 'package:budgetti/models/budget.dart' as model_budget;
import 'package:budgetti/models/installment.dart' as model_installment;
import 'package:budgetti/models/piva.dart' as model_piva;
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

class FinanceService {
  final AppDatabase _db;
  final String _userId;
  bool _initialized = false;

  // IconData (not raw ints) so the codepoint can never silently drift from
  // the glyph it names — which is how the original seed shipped wrong icons.
  static final List<({String name, IconData icon, int color, String type})>
  _defaultCategories = [
    // Expenses
    (name: 'Groceries', icon: Icons.local_grocery_store, color: 0xFF4CAF50, type: 'expense'),
    (name: 'Transport', icon: Icons.directions_car, color: 0xFF2196F3, type: 'expense'),
    (name: 'Dining', icon: Icons.restaurant, color: 0xFFFF9800, type: 'expense'),
    (name: 'Shopping', icon: Icons.shopping_bag, color: 0xFF9C27B0, type: 'expense'),
    (name: 'Entertainment', icon: Icons.movie, color: 0xFFFF5722, type: 'expense'),
    (name: 'Health', icon: Icons.local_hospital, color: 0xFFF44336, type: 'expense'),
    (name: 'Bills', icon: Icons.receipt_long, color: 0xFF607D8B, type: 'expense'),
    // Income
    (name: 'Salary', icon: Icons.payments, color: 0xFF009688, type: 'income'),
    (name: 'Freelance', icon: Icons.laptop_mac, color: 0xFF3F51B5, type: 'income'),
    (name: 'Investments', icon: Icons.trending_up, color: 0xFF673AB7, type: 'income'),
  ];

  static const List<({String name, int color})> _defaultTags = [
    (name: 'Vacation', color: 0xFFE91E63),
    (name: 'Family', color: 0xFF9C27B0),
    (name: 'Work', color: 0xFF3F51B5),
    (name: 'Personal', color: 0xFF00BCD4),
    (name: 'Gift', color: 0xFFFF5722),
  ];

  /// What follows a transaction write (see [afterTransactionWrite]): the
  /// budget check of a category and the Google Sheets sync. Both are absent in
  /// the background isolate and in most tests, where a write is only a write.
  /// The budget check is a function, not a `NotificationLogic`, because that
  /// class reads the ledger through this one.
  final Future<void> Function(model_txn.Transaction)? _checkBudget;
  final SheetsSyncService? _sheets;

  FinanceService(
    this._db,
    this._userId, {
    Future<void> Function(model_txn.Transaction)? checkBudget,
    SheetsSyncService? sheets,
  })  : _checkBudget = checkBudget,
        _sheets = sheets;


  /// True when the database already holds an account, a category or a tag —
  /// from any user, deleted or not.
  Future<bool> _hasAnyUserData() async {
    for (final rows in [
      await (_db.select(_db.accounts)..limit(1)).get(),
      await (_db.select(_db.categories)..limit(1)).get(),
      await (_db.select(_db.tags)..limit(1)).get(),
    ]) {
      if (rows.isNotEmpty) return true;
    }
    return false;
  }

  /// Ensures user has default data (account, categories, tags)
  Future<void> _ensureUserDefaults() async {
    if (_initialized) return;
    _initialized = true;

    // Seed only a genuinely empty database — never "empty for this user".
    // A per-user check re-seeds whenever the rows are there but attributed to
    // someone else: userId-less legacy rows, or rows _unifyUserId is about to
    // re-stamp onto the PocketBase id. That produced a second copy of every
    // default. Soft-deleted rows count as existing on purpose, so re-seeding
    // can't resurrect something deliberately deleted.
    final hasAny = await _hasAnyUserData();

    if (!hasAny) {
      // Create the main account for this user
      await _db
          .into(_db.accounts)
          .insert(
            AccountsCompanion.insert(
              id: '${_userId}_main',
              name: 'Main Account',
              balance: const Value(0.0),
              currency: const Value('EUR'),
              providerName: const Value('Local'),
              userId: Value(_userId),
              lastUpdated: Value(DateTime.now()),
            ),
            mode: InsertMode.insertOrIgnore,
          );

      // Create default categories for this user
      await _db.batch((batch) {
        batch.insertAll(
          _db.categories,
          _defaultCategories.map((d) {
            return CategoriesCompanion.insert(
              id: '${_userId}_cat_${d.name}',
              name: d.name,
              iconCode: d.icon.codePoint,
              colorHex: d.color,
              type: d.type,
              userId: Value(_userId),
              lastUpdated: Value(DateTime.now()),
            );
          }),
        );
      });

      // Create default tags for this user
      await _db.batch((batch) {
        batch.insertAll(
          _db.tags,
          _defaultTags.map((d) {
            return TagsCompanion.insert(
              id: '${_userId}_tag_${d.name}',
              name: d.name,
              colorHex: d.color,
              userId: Value(_userId),
              lastUpdated: Value(DateTime.now()),
            );
          }),
        );
      });
    }

    // Rewrite default-category icons still holding a legacy (broken) codepoint.
    await _repairDefaultCategoryIcons();
    // Give every expense category without a palette slot one, once. A sync runs
    // it again after its pull (PocketBaseSyncService.afterCategoriesPull), which is
    // where a slot another device assigned is learned first; see color_slots.dart
    // for why two devices that backfill apart still converge.
    await backfillColorSlots(_db, _userId);
  }

  static DateTime? _startOfDay(DateTime? d) =>
      d == null ? null : DateTime(d.year, d.month, d.day);

  Future<List<model_account.Account>> getAccounts() async {
    // Ensure user has default data on first access
    await _ensureUserDefaults();

    // 1. Fetch all accounts not deleted for this user
    final accountsDb =
        await (_db.select(_db.accounts)..where(
              (tbl) => tbl.isDeleted.equals(false) & tbl.userId.equals(_userId),
            ))
            .get();

    final Map<String, double> transactionSums = {};

    for (final acc in accountsDb) {
      final accId = acc.id;
      // Truncated to midnight: the wallet sheet shows a *date* ("From Jun 23,
      // 2026") but stores a timestamp — a wallet created at 21:47 would drop
      // that same day's movements, and a transfer stamped 00:00 is exactly
      // what lands there.
      final startDate = _startOfDay(acc.initialBalanceDate);

      // Calculate source sums (Income/Expense/Transfer Source)
      final sourceSumExpr = _db.transactions.type
          .caseMatch(
            when: {
              const Constant('transfer'):
                  _db.transactions.amount * const Constant(-1.0),
            },
            orElse: _db.transactions.amount,
          )
          .sum();

      final sourceQuery = _db.selectOnly(_db.transactions)
        ..addColumns([sourceSumExpr])
        ..where(
          _db.transactions.isDeleted.equals(false) &
              _db.transactions.userId.equals(_userId) &
              _db.transactions.accountId.equals(accId),
        );

      if (startDate != null) {
        sourceQuery.where(
          _db.transactions.date.isBetween(
            Constant(startDate),
            Constant(DateTime(2100)),
          ),
        );
      }

      final sourceRow = await sourceQuery.getSingle();
      final sourceSum = sourceRow.read(sourceSumExpr) ?? 0.0;

      // Calculate dest sums (Transfer Destination)
      final destSumExpr = _db.transactions.amount.sum();
      final destQuery = _db.selectOnly(_db.transactions)
        ..addColumns([destSumExpr])
        ..where(
          _db.transactions.isDeleted.equals(false) &
              _db.transactions.userId.equals(_userId) &
              _db.transactions.type.equals('transfer') &
              _db.transactions.toAccountId.equals(accId),
        );

      if (startDate != null) {
        destQuery.where(
          _db.transactions.date.isBetween(
            Constant(startDate),
            Constant(DateTime(2100)),
          ),
        );
      }

      final destRow = await destQuery.getSingle();
      final destSum = destRow.read(destSumExpr) ?? 0.0;

      transactionSums[accId] = sourceSum + destSum;
    }

    return accountsDb.map((acc) {
      final sum = transactionSums[acc.id] ?? 0.0;
      return model_account.Account(
        id: acc.id,
        name: acc.name,
        // db.balance acts as initial balance
        balance: acc.balance + sum,
        currency: acc.currency,
        providerName: acc.providerName ?? 'Local',
        initialBalance: acc.balance,
        isDefault: acc.isDefault,
        initialBalanceDate: acc.initialBalanceDate,
      );
    }).toList();
  }

  /// Live accounts with derived balances. Balances fold in transactions, so
  /// the pulse watches both tables — a synced transaction must move the
  /// balance even when the accounts table itself didn't change.
  Stream<List<model_account.Account>> watchAccounts() {
    final pulse = _db
        .customSelect(
          'SELECT (SELECT COUNT(*) FROM accounts) + '
          '(SELECT COUNT(*) FROM transactions) AS rows',
          readsFrom: {_db.accounts, _db.transactions},
        )
        .watch();
    return pulse.asyncMap((_) => getAccounts());
  }

  Future<void> addAccount(model_account.Account account) async {
    final accountId = account.id.isEmpty ? const Uuid().v4() : account.id;

    if (account.isDefault) {
      // Unset other defaults
      await (_db.update(_db.accounts)..where((t) => t.userId.equals(_userId)))
          .write(AccountsCompanion(
            isDefault: const Value(false),
            lastUpdated: Value(DateTime.now()), // must bump so the un-defaulting syncs
          ));
    }

    await _db.into(_db.accounts).insert(AccountsCompanion.insert(
            id: accountId,
      name: account.name,
      balance: Value(account.balance), // Storing initial balance
      currency: Value(account.currency),
      providerName: Value(account.providerName),
            userId: Value(_userId),
            isDefault: Value(account.isDefault),
            initialBalanceDate: Value(account.initialBalanceDate),
      lastUpdated: Value(DateTime.now()),
    ));
  }

  Future<void> updateAccount(model_account.Account account) async {
    if (account.isDefault) {
      // Unset other defaults for this user
      await (_db.update(_db.accounts)..where(
            (t) => t.userId.equals(_userId) & t.id.equals(account.id).not(),
          ))
          .write(AccountsCompanion(
            isDefault: const Value(false),
            lastUpdated: Value(DateTime.now()), // must bump so the un-defaulting syncs
          ));
    }

    await (_db.update(_db.accounts)..where((t) => t.id.equals(account.id))).write(AccountsCompanion(
      name: Value(account.name),
      balance: Value(account.initialBalance), // Update initial balance
      currency: Value(account.currency),
        isDefault: Value(account.isDefault),
        initialBalanceDate: Value(account.initialBalanceDate),
      lastUpdated: Value(DateTime.now()),
    ));
  }

  Future<void> deleteAccount(String id) async {
    await (_db.update(_db.accounts)..where((t) => t.id.equals(id))).write(AccountsCompanion(
      isDeleted: const Value(true),
      lastUpdated: Value(DateTime.now()),
    ));
  }

  Future<List<model_txn.Transaction>> getTransactions({
    String? accountId,
    DateTime? startDate,
    DateTime? endDate,
    List<String>? categories,
    List<String>? tags,
    String? search,
    int? limit,
    int? offset,
  }) async {
    var query = _db.select(_db.transactions)
      ..where((tbl) => tbl.isDeleted.equals(false) & tbl.userId.equals(_userId));

    // A transfer belongs to both wallets: filtering on the source alone hid
    // the incoming leg from the destination's own history. Only a real
    // transfer counts as incoming, the same rule getAccounts() uses for the
    // balance, so a row retyped away from 'transfer' (the old category chip)
    // that still carries toAccountId doesn't show up where it moved no money.
    if (accountId != null) {
      query.where((tbl) =>
          tbl.accountId.equals(accountId) |
          (tbl.toAccountId.equals(accountId) & tbl.type.equals('transfer')));
    }

    if (startDate != null || endDate != null) {
      query.where(
        (tbl) => tbl.date.isBetween(
          Constant(startDate ?? DateTime(1900)),
          Constant(endDate ?? DateTime(2100)),
        ),
      );
    }

    if (categories != null && categories.isNotEmpty) {
      query.where((tbl) => tbl.category.isIn(categories));
    }

    // Filtering in SQL (not in memory after LIMIT): an in-memory filter
    // shrinks each page, so pagination's hasMore flips false early and
    // matching rows beyond the first short page go missing.
    if (tags != null && tags.isNotEmpty) {
      query.where((tbl) => _hasAnyTag(tags));
    }

    final searchSql = _searchSql(search);
    if (searchSql != null) {
      query.where((tbl) => CustomExpression<bool>(searchSql));
    }

    query.orderBy([
      (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc),
      (t) => OrderingTerm(expression: t.lastUpdated, mode: OrderingMode.desc),
    ]);

    if (limit != null) {
      query.limit(limit, offset: offset);
    }

    final result = await query.get();
    return result.map(_toModelTx).toList();
  }

  /// Fires after any write to the transactions table — this isolate's, a sync
  /// pull's, an import's, and the resume-time `markTablesUpdated`. For a
  /// snapshot list (pagination) that can't use [watchTransactions].
  Stream<void> transactionUpdates() =>
      _db.tableUpdates(TableUpdateQuery.onTable(_db.transactions));

  /// Drift row → domain model, shared by every transactions read.
  model_txn.Transaction _toModelTx(Transaction t) => model_txn.Transaction(
        id: t.id,
        accountId: t.accountId ?? '1',
        toAccountId: t.toAccountId,
        amount: t.amount,
        description: t.description,
        category: t.category,
        type: t.type,
        date: t.date,
        tags: t.tags ?? [],
        installmentId: t.installmentId,
        othersShare: t.othersShare,
        reimbursesId: (t.reimbursesId ?? '').isEmpty ? null : t.reimbursesId,
        taxCommitmentId:
            (t.taxCommitmentId ?? '').isEmpty ? null : t.taxCommitmentId,
      );

  /// Drift row → engine profile. The engine class has no `id`/`isDeleted`, and
  /// its `incomeCategories` is never null (a NULL column means "no categories"),
  /// nor is its `declaredIncome` (a NULL column is `{}`, "never answered").
  model_piva.PivaProfileData _toPivaProfile(PivaProfile row) =>
      model_piva.PivaProfileData(
        atecoCode: row.atecoCode,
        coefficient: row.coefficient,
        startYear: row.startYear,
        startupRate: row.startupRate,
        fundType: row.fundType,
        fundName: row.fundName,
        subjectiveRate: row.subjectiveRate,
        integrativeRate: row.integrativeRate,
        minSubjective: row.minSubjective,
        minIntegrative: row.minIntegrative,
        inpsReduction: row.inpsReduction,
        incomeCategories: row.incomeCategories ?? const [],
        declaredIncome: row.declaredIncome ?? const {},
        fundYear: row.fundYear,
        under35: row.under35,
      );

  /// Days pass through untouched: `DateTime?` local, `null` = no day.
  model_piva.PivaPaymentData _toPivaPayment(PivaPayment row) =>
      model_piva.PivaPaymentData(
        id: row.id,
        key: row.key,
        kind: row.kind,
        label: row.label,
        dueDate: row.dueDate,
        amount: row.amount,
        paidDate: row.paidDate,
        note: row.note,
        isDeleted: row.isDeleted,
      );

  Stream<List<model_txn.Transaction>> watchTransactions({
    String? accountId,
    DateTime? startDate,
    DateTime? endDate,
    List<String>? categories,
    List<String>? tags,
  }) {
    var query = _db.select(_db.transactions)
      ..where((tbl) => tbl.isDeleted.equals(false) & tbl.userId.equals(_userId));

    // A transfer belongs to both wallets: filtering on the source alone hid
    // the incoming leg from the destination's own history. Only a real
    // transfer counts as incoming, the same rule getAccounts() uses for the
    // balance, so a row retyped away from 'transfer' (the old category chip)
    // that still carries toAccountId doesn't show up where it moved no money.
    if (accountId != null) {
      query.where((tbl) =>
          tbl.accountId.equals(accountId) |
          (tbl.toAccountId.equals(accountId) & tbl.type.equals('transfer')));
    }

    if (startDate != null || endDate != null) {
      query.where(
        (tbl) => tbl.date.isBetween(
          Constant(startDate ?? DateTime(1900)),
          Constant(endDate ?? DateTime(2100)),
        ),
      );
    }

    if (categories != null && categories.isNotEmpty) {
      query.where((tbl) => tbl.category.isIn(categories));
    }

    if (tags != null && tags.isNotEmpty) {
      query.where((tbl) => _hasAnyTag(tags));
    }

    query.orderBy([
      (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc),
      (t) => OrderingTerm(expression: t.lastUpdated, mode: OrderingMode.desc),
    ]);

    return query.watch().map((result) => result.map(_toModelTx).toList());
  }

  /// The rows the installment screens filter client-side: charges linked to
  /// any plan, plus unlinked expenses (attach-a-payment candidates). Replaces
  /// their full-ledger watch — unlinked income and transfers are noise there.
  /// An expense is a non-transfer with a negative amount (the model's rule),
  /// not whatever `type` says.
  Stream<List<model_txn.Transaction>> watchInstallmentRelevant() {
    final query = _db.select(_db.transactions)
      ..where((tbl) =>
          tbl.isDeleted.equals(false) &
          tbl.userId.equals(_userId) &
          (tbl.installmentId.isNotNull() |
              (tbl.type.equals('transfer').not() &
                  tbl.amount.isSmallerThanValue(0))))
      ..orderBy([
        (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc),
        (t) => OrderingTerm(expression: t.lastUpdated, mode: OrderingMode.desc),
      ]);
    return query.watch().map((result) => result.map(_toModelTx).toList());
  }

  /// The raw source of `receivable` (finance_math.dart): every shared expense
  /// (`others_share > 0`) and every reimbursement (non-empty `reimburses_id`,
  /// `''` counts as none), with their stored amounts. No date window: an old
  /// dinner can still be owed and its reimbursement can arrive months later, so
  /// a windowed list would miss either half. Not `ownView`ed — that drops
  /// exactly the rows `receivable` sums.
  Stream<List<model_txn.Transaction>> watchShareRelevant() {
    final query = _db.select(_db.transactions)
      ..where((tbl) =>
          tbl.isDeleted.equals(false) &
          tbl.userId.equals(_userId) &
          (tbl.othersShare.isBiggerThanValue(0) |
              (tbl.reimbursesId.isNotNull() &
                  tbl.reimbursesId.equals('').not())))
      ..orderBy([
        (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc),
        (t) => OrderingTerm(expression: t.lastUpdated, mode: OrderingMode.desc),
      ]);
    return query.watch().map((result) => result.map(_toModelTx).toList());
  }

  /// Every income row of the ledger, whatever the date: the Partita IVA figures
  /// read the whole history (the acconti of a year look at the years before
  /// it), so no window. Same rule as `Transaction.isIncome` — a non-transfer
  /// with a positive amount — plus the expenses linked to a tax commitment, which
  /// the engine takes the payments from. The profile's categories are the engine's filter
  /// (`pivaIncome`), not SQL's, so editing them needs no new query.
  MultiSelectable<Transaction> _pivaIncomeQuery() =>
      _db.select(_db.transactions)
        ..where((tbl) =>
            tbl.isDeleted.equals(false) &
            tbl.userId.equals(_userId) &
            tbl.type.equals('transfer').not() &
            (tbl.amount.isBiggerThanValue(0) |
                (tbl.taxCommitmentId.isNotNull() &
                    tbl.taxCommitmentId.equals('').not())))
        ..orderBy([
          (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc),
          (t) => OrderingTerm(expression: t.lastUpdated, mode: OrderingMode.desc),
        ]);

  Stream<List<model_txn.Transaction>> watchPivaIncome() =>
      _pivaIncomeQuery().watch().map((rows) => rows.map(_toModelTx).toList());

  /// One-shot twin of [watchPivaIncome], for callers with no providers (the
  /// background isolate).
  Future<List<model_txn.Transaction>> getPivaIncome() async =>
      (await _pivaIncomeQuery().get()).map(_toModelTx).toList();

  /// The day the ledger starts: the date of the first live transaction of the
  /// user, any type (expenses and transfers too), or null when there is none.
  /// `askDeclaredIncome` (models/piva.dart) takes it: the Partita IVA income
  /// rows alone would put the start too late.
  Selectable<DateTime> _ledgerStartQuery() => (_db.select(_db.transactions)
        ..where((t) => t.isDeleted.equals(false) & t.userId.equals(_userId))
        ..orderBy([(t) => OrderingTerm(expression: t.date)])
        ..limit(1))
      .map((t) => t.date);

  Future<DateTime?> getLedgerStart() => _ledgerStartQuery().getSingleOrNull();
  Stream<DateTime?> watchLedgerStart() => _ledgerStartQuery().watchSingleOrNull();

  /// Totals over exactly the filter the ledger page queries — a SQL
  /// aggregate watched on the transactions table, instead of re-watching and
  /// re-mapping the whole ledger on the UI isolate. Classification mirrors
  /// the model: income/expense = non-transfer by sign, transfers excluded.
  ///
  /// Income and expense are the owner's share, the `ownView` rule of
  /// `finance_math.dart` written in SQL (it cannot call Dart): a reimbursement
  /// (non-empty `reimburses_id`) is no income, and a shared expense counts what
  /// the others do not owe, never below 0. The count is every row the list
  /// shows (a transfer too, the shared expense and its reimbursement both);
  /// the expense count is the expenses among them, what an average spend divides by.
  /// Returns (income, expense, count, expense count).
  Stream<(double, double, int, int)> watchTotals({
    String? accountId,
    DateTime? startDate,
    DateTime? endDate,
    List<String>? categories,
    List<String>? tags,
    String? search,
  }) {
    final where = <String>['is_deleted = 0', 'user_id = ?'];
    final vars = <Variable>[Variable(_userId)];
    if (accountId != null) {
      // The list's own account rule (see getTransactions): a transfer belongs
      // to both of its accounts, so its incoming leg is counted under the
      // destination, or "Mostra N movimenti" would be one short of the list.
      where.add("(account_id = ? OR (to_account_id = ? AND type = 'transfer'))");
      vars.addAll([Variable(accountId), Variable(accountId)]);
    }
    if (startDate != null || endDate != null) {
      where.add('date BETWEEN ? AND ?');
      vars.add(Variable(startDate ?? DateTime(1900)));
      vars.add(Variable(endDate ?? DateTime(2100)));
    }
    if (categories != null && categories.isNotEmpty) {
      where.add('category IN (${List.filled(categories.length, '?').join(', ')})');
      vars.addAll([for (final c in categories) Variable(c)]);
    }
    if (tags != null && tags.isNotEmpty) {
      // Same whole-element json_each match as _hasAnyTag — escaped literals,
      // the only form customSelect can embed.
      final literals = [for (final t in tags) "'${t.replaceAll("'", "''")}'"];
      where.add(
          'json_valid(tags) AND EXISTS (SELECT 1 FROM json_each(transactions.tags) WHERE value IN (${literals.join(', ')}))');
    }
    final searchSql = _searchSql(search);
    if (searchSql != null) where.add(searchSql);
    return _db
        .customSelect(
          'SELECT '
          'COALESCE(SUM(CASE WHEN type != \'transfer\' AND amount > 0 AND COALESCE(reimburses_id, \'\') = \'\' THEN amount ELSE 0 END), 0) AS income, '
          'COALESCE(SUM(CASE WHEN type != \'transfer\' AND amount < 0 THEN MAX(0, ROUND(-amount - others_share, 2)) ELSE 0 END), 0) AS expense, '
          // COALESCE the sums: SUM over no rows is NULL, and an unwrapped
          // count threw on an empty filter, leaving the UI on stale totals.
          'COUNT(*) AS count, '
          'COALESCE(SUM(CASE WHEN type != \'transfer\' AND amount < 0 THEN 1 ELSE 0 END), 0) AS expense_count '
          'FROM transactions WHERE ${where.join(' AND ')}',
          variables: vars,
          readsFrom: {_db.transactions},
        )
        .watch()
        .map((rows) {
      final r = rows.single;
      return (
        r.read<double>('income'),
        r.read<double>('expense'),
        r.read<int>('count'),
        r.read<int>('expense_count'),
      );
    });
  }

  /// SQL-level tag membership: the tags column is a JSON array, so match via
  /// json_each — an exact element compare, where a LIKE on the raw text would
  /// also hit substrings ("Gift" matching "Gifts"). json_valid guards legacy
  /// rows that might not hold JSON at all. CustomExpression is raw SQL only,
  /// so tags are embedded as escaped string literals ('' is the only SQLite
  /// string escape — nothing else can break out of the quotes).
  Expression<bool> _hasAnyTag(List<String> tags) {
    final literals = [for (final t in tags) "'${t.replaceAll("'", "''")}'"];
    return CustomExpression<bool>(
      'json_valid(tags) AND EXISTS (SELECT 1 FROM json_each(transactions.tags) '
      'WHERE value IN (${literals.join(', ')}))',
    );
  }

  /// The ledger search as one SQL predicate, or null for a blank query. Every
  /// whitespace-separated term must hit the description or the category, or —
  /// when it reads as a number — equal the amount to the cent (sign ignored,
  /// "12,5" and "12.50" alike). Same escaped-literal embedding as [_hasAnyTag],
  /// and shared by the page query and the totals so the hero can't disagree
  /// with the list. ponytail: LIKE folds ASCII case only ("è" vs "È" differ),
  /// and an amount must be typed whole — swap in FTS/prefix matching if either
  /// proves annoying.
  String? _searchSql(String? query) {
    final terms = (query ?? '').split(RegExp(r'\s+')).where((t) => t.isNotEmpty);
    if (terms.isEmpty) return null;
    final clauses = <String>[];
    for (final term in terms) {
      final escaped = term
          .replaceAllMapped(RegExp(r'[\\%_]'), (m) => '\\${m[0]}')
          .replaceAll("'", "''");
      final like = "LIKE '%$escaped%' ESCAPE '\\'";
      final amount = parseAmount(term)?.abs();
      final byAmount = amount != null && amount.isFinite
          ? ' OR ROUND(ABS(transactions.amount), 2) = ${amount.toStringAsFixed(2)}'
          : '';
      clauses.add(
        '(transactions.description $like OR transactions.category $like$byAmount)',
      );
    }
    return clauses.join(' AND ');
  }

  /// The two split columns as they may be stored: a share only on an expense,
  /// clamped to [0, |amount|] (the server rejects a negative one); a
  /// reimbursement id only on an income, a tax commitment only on an expense. [addTransaction] and
  /// [updateTransaction] both take it, so a type changed behind the editor's
  /// back (`copyWith(type:)` on the page of a transaction) clears what no longer applies.
  ({double share, String? reimburses, String? tax}) _splitColumns(
    model_txn.Transaction t,
  ) =>
      (
        share: t.type == 'expense' ? clampShare(t.othersShare, t.amount) : 0.0,
        reimburses:
            t.type == 'income' && t.amount > 0 && (t.reimbursesId ?? '').isNotEmpty
                ? t.reimbursesId
                : null,
        tax: t.isExpense && (t.taxCommitmentId ?? '').isNotEmpty
            ? t.taxCommitmentId
            : null,
      );

  /// A transfer into its own wallet moves nothing: the last line for every
  /// caller, the screens say it more kindly before saving. A transfer with no
  /// destination is not refused here: the Google Sheets import has none to give.
  void _refuseSelfTransfer(model_txn.Transaction t) {
    if (t.type == 'transfer' && t.toAccountId == t.accountId) {
      throw ArgumentError('A transfer needs a destination other than its source');
    }
  }

  /// Adds [transaction] and runs what follows a write ([afterTransactionWrite]).
  /// `followUp: false` is the plain write, for a caller that is itself the
  /// follow-up (the Sheets sync) or that writes inside a database transaction
  /// and follows up once it has committed (approving a draft).
  Future<void> addTransaction(
    model_txn.Transaction transaction, {
    bool followUp = true,
  }) async {
    _refuseSelfTransfer(transaction);
    final split = _splitColumns(transaction);
    await _db.into(_db.transactions).insert(TransactionsCompanion.insert(
      id: transaction.id.isEmpty ? const Uuid().v4() : transaction.id,
      accountId: Value(transaction.accountId),
            toAccountId: Value(transaction.toAccountId),
      amount: transaction.amount,
      description: transaction.description,
      category: transaction.category,
            type: Value(transaction.type),
      date: transaction.date,
      tags: Value(transaction.tags),
            installmentId: Value(transaction.installmentId),
            othersShare: Value(split.share),
            reimbursesId: Value(split.reimburses),
            taxCommitmentId: Value(split.tax),
            userId: Value(_userId),
      lastUpdated: Value(DateTime.now()),
    ));
    if (followUp) afterTransactionWrite(transaction);
  }

  /// Adds [transactions] as one batch (an import): all the rows or none, then
  /// the follow-up once for the lot, one budget check per category touched and
  /// one Sheets sync ([afterTransactionWrites]).
  Future<void> addTransactions(List<model_txn.Transaction> transactions) async {
    if (transactions.isEmpty) return;
    await _db.transaction(() async {
      for (final t in transactions) {
        await addTransaction(t, followUp: false);
      }
    });
    afterTransactionWrites(transactions);
  }

  /// As [addTransaction], for a row that exists.
  Future<void> updateTransaction(
    model_txn.Transaction transaction, {
    bool followUp = true,
  }) async {
    _refuseSelfTransfer(transaction);
    final split = _splitColumns(transaction);
    await (_db.update(_db.transactions)..where((t) => t.id.equals(transaction.id))).write(TransactionsCompanion(
      accountId: Value(transaction.accountId),
        toAccountId: Value(transaction.toAccountId),
      amount: Value(transaction.amount),
      description: Value(transaction.description),
      category: Value(transaction.category),
        type: Value(transaction.type),
      date: Value(transaction.date),
      tags: Value(transaction.tags),
      installmentId: Value(transaction.installmentId),
      othersShare: Value(split.share),
      reimbursesId: Value(split.reimburses),
      taxCommitmentId: Value(split.tax),
      lastUpdated: Value(DateTime.now()),
    ));
    if (followUp) afterTransactionWrite(transaction);
  }

  /// Deletes the rows [ids] and starts one Sheets sync for the lot, with no
  /// budget check: money was removed, not spent. `followUp` as in
  /// [addTransaction].
  Future<void> deleteTransactions(
    List<String> ids, {
    bool followUp = true,
  }) async {
    if (ids.isEmpty) return;
    await (_db.update(_db.transactions)..where((t) => t.id.isIn(ids))).write(TransactionsCompanion(
      isDeleted: const Value(true),
      lastUpdated: Value(DateTime.now()),
    ));
    if (followUp) afterTransactionWrite();
  }

  /// Starts what follows a transaction write that succeeded: the budget check
  /// of [written]'s category (an expense or an income, never a transfer; pass
  /// nothing after a delete), then one Google Sheets sync. Nothing here is
  /// awaited by the caller: the row is saved, and the screen that saved it
  /// must not wait on ledger reads, the notification plugin and the network.
  /// A failure of either is logged and never reaches the caller.
  void afterTransactionWrite([model_txn.Transaction? written]) =>
      afterTransactionWrites([if (written != null) written]);

  /// [afterTransactionWrite] for a batch: one budget check per distinct
  /// category of [written] (the check reads only the category, so the first
  /// row of each stands for the rest) and one Sheets sync for the lot.
  void afterTransactionWrites(Iterable<model_txn.Transaction> written) {
    final perCategory = <String, model_txn.Transaction>{};
    for (final t in written) {
      if (t.type != 'transfer') perCategory.putIfAbsent(t.category, () => t);
    }
    _followUps = Future.wait([_followUps, _followUp(perCategory.values)]);
  }

  /// Completes when every follow-up started so far has ended, whatever became
  /// of it: what a test waits on, since no write does.
  Future<void> get followUpsDone => _followUps;
  Future<void> _followUps = Future.value();

  Future<void> _followUp(Iterable<model_txn.Transaction> toCheck) async {
    for (final t in toCheck) {
      try {
        await _checkBudget?.call(t);
      } catch (e, s) {
        debugPrint('Budget check after a write failed: $e\n$s');
      }
    }
    try {
      await syncSheets();
    } catch (e, s) {
      debugPrint('Sheets sync after a write failed: $e\n$s');
    }
  }

  /// A full bidirectional sync with Google Sheets; a no-op when not signed in
  /// or already syncing. What the sheet adds or deletes reaches the ledger
  /// through the plain write, so a sync never starts another one.
  Future<SyncResult> syncSheets() async {
    final sheets = _sheets;
    if (sheets == null) return SyncResult();
    final accounts = await getAccounts();
    return sheets.sync(
      appTransactions: await getTransactions(),
      accountNameToId: {for (final a in accounts) a.name: a.id},
      accountIdToName: {for (final a in accounts) a.id: a.name},
      onDeleteFromApp: (ids) => deleteTransactions(ids, followUp: false),
      onImportToApp: (txs) async {
        for (final tx in txs) {
          await addTransaction(tx, followUp: false);
        }
      },
    );
  }

  MultiSelectable<Category> _categoriesQuery() =>
      _db.select(_db.categories)
        ..where(
          (tbl) => tbl.isDeleted.equals(false) & tbl.userId.equals(_userId),
        )
        ..orderBy([
          (t) => OrderingTerm(expression: t.name),
          (t) => OrderingTerm(expression: const CustomExpression<int>('rowid')),
        ]);

  /// Two seeders once gave every default a twin, and the upgrade that used to
  /// soft-delete the twins hid real data, so the twins now just stay out of the
  /// lists: one row per [key], the first of [rows] (oldest, by the query order).
  static List<T> _onePerKey<T>(Iterable<T> rows, String Function(T) key) {
    final seen = <String>{};
    return [for (final r in rows) if (seen.add(key(r))) r];
  }

  // Same name + type = the same category (an income and an expense may share one).
  static String _categoryKey(Category c) => '${c.name}\u0000${c.type}';

  Future<List<model.Category>> getCategories() async {
    final rows = await _categoriesQuery().get();
    return _onePerKey(rows, _categoryKey).map(_toCategory).toList();
  }

  Stream<List<model.Category>> watchCategories() => _categoriesQuery()
      .watch()
      .map((rows) => _onePerKey(rows, _categoryKey).map(_toCategory).toList());

  model.Category _toCategory(Category c) => model.Category(
        id: c.id,
        userId: c.userId ?? 'local',
        name: c.name,
        iconCode: c.iconCode,
        colorHex: c.colorHex,
        type: c.type,
        description: c.description,
        colorSlot: c.colorSlot,
      );

  Future<void> addCategory(model.Category category) async {
    // An expense takes its palette slot now and keeps it (see color_slots.dart).
    final slot = category.type == 'expense'
        ? (category.colorSlot ?? await nextColorSlot(_db, _userId))
        : category.colorSlot;
    await _db.into(_db.categories).insert(CategoriesCompanion.insert(
      id: category.id.isEmpty ? const Uuid().v4() : category.id,
      name: category.name,
      iconCode: category.iconCode,
      colorHex: category.colorHex,
      type: category.type,
      description: Value(category.description),
      colorSlot: Value(slot),
            userId: Value(_userId), 
      lastUpdated: Value(DateTime.now()),
    ));
  }

  Future<void> updateCategory(model.Category category) async {
    final old = await (_db.select(_db.categories)
          ..where((t) => t.id.equals(category.id)))
        .getSingle();
    await _db.transaction(() async {
      // A category turned into an expense gets a slot on the spot; one turned into
      // income keeps its slot (unused while income, back if the type flips back).
      final slot = category.colorSlot ??
          old.colorSlot ??
          (category.type == 'expense' && old.type != 'expense'
              ? await nextColorSlot(_db, _userId)
              : null);
      await (_db.update(_db.categories)..where(_sameCategory(old))).write(CategoriesCompanion(
        name: Value(category.name),
        iconCode: Value(category.iconCode),
        colorHex: Value(category.colorHex),
        type: Value(category.type),
        description: Value(category.description),
        colorSlot: slot == null ? const Value.absent() : Value(slot),
        lastUpdated: Value(DateTime.now()),
      ));
      // A rename follows into every row that stores the label by name —
      // otherwise history stays on the old name and fragments.
      if (old.name != category.name) {
        final now = DateTime.now();
        await (_db.update(_db.transactions)
              ..where((t) =>
                  t.category.equals(old.name) & t.userId.equals(_userId)))
            .write(TransactionsCompanion(
          category: Value(category.name),
          lastUpdated: Value(now),
        ));
        await (_db.update(_db.budgets)
              ..where((t) =>
                  t.category.equals(old.name) & t.userId.equals(_userId)))
            .write(BudgetsCompanion(
          category: Value(category.name),
          lastUpdated: Value(now),
        ));
        await (_db.update(_db.installments)
              ..where((t) =>
                  t.category.equals(old.name) & t.userId.equals(_userId)))
            .write(InstallmentsCompanion(
          category: Value(category.name),
          lastUpdated: Value(now),
        ));
        await (_db.update(_db.pendingTransactions)
              ..where((t) =>
                  t.suggestedCategory.equals(old.name) &
                  t.userId.equals(_userId)))
            .write(PendingTransactionsCompanion(
          suggestedCategory: Value(category.name),
        ));
      }
    });
  }

  /// The live rows one list entry stands for: [row] and every twin with its name
  /// and type (the lists show one per key — see [_onePerKey]). Editing or deleting
  /// the visible row has to reach them all, or a hidden twin takes its place.
  Expression<bool> Function(Categories) _sameCategory(Category row) =>
      (t) =>
          t.id.equals(row.id) |
          (t.isDeleted.equals(false) &
              t.userId.equals(_userId) &
              t.name.equals(row.name) &
              t.type.equals(row.type));

  Expression<bool> Function(Tags) _sameTag(Tag row) => (t) =>
      t.id.equals(row.id) |
      (t.isDeleted.equals(false) &
          t.userId.equals(_userId) &
          t.name.equals(row.name));

  Future<void> deleteCategory(String id) async {
    final row = await (_db.select(_db.categories)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    await (_db.update(_db.categories)
          ..where(row == null ? (t) => t.id.equals(id) : _sameCategory(row)))
        .write(CategoriesCompanion(
      isDeleted: const Value(true),
      lastUpdated: Value(DateTime.now()),
    ));
  }

  MultiSelectable<Tag> _tagsQuery() => _db.select(_db.tags)
    ..where((tbl) => tbl.isDeleted.equals(false) & tbl.userId.equals(_userId))
    ..orderBy([
      (t) => OrderingTerm(expression: const CustomExpression<int>('rowid')),
    ]);

  Future<List<model_tag.Tag>> getTags() async =>
      _onePerKey(await _tagsQuery().get(), (t) => t.name).map(_toTag).toList();

  Stream<List<model_tag.Tag>> watchTags() => _tagsQuery()
      .watch()
      .map((rows) => _onePerKey(rows, (t) => t.name).map(_toTag).toList());

  model_tag.Tag _toTag(Tag t) => model_tag.Tag(
        id: t.id,
        userId: t.userId ?? 'local',
        name: t.name,
        colorHex: t.colorHex,
      );

  Future<void> addTag(model_tag.Tag tag) async {
    await _db.into(_db.tags).insert(TagsCompanion.insert(
      id: tag.id.isEmpty ? const Uuid().v4() : tag.id,
      name: tag.name,
      colorHex: tag.colorHex,
            userId: Value(_userId),
      lastUpdated: Value(DateTime.now()),
    ));
  }

  Future<void> updateTag(model_tag.Tag tag) async {
    final old = await (_db.select(_db.tags)..where((t) => t.id.equals(tag.id)))
        .getSingle();
    await _db.transaction(() async {
      await (_db.update(_db.tags)..where(_sameTag(old))).write(TagsCompanion(
        name: Value(tag.name),
        colorHex: Value(tag.colorHex),
        lastUpdated: Value(DateTime.now()),
      ));
      if (old.name != tag.name) {
        // tags is a JSON array — rewrite only exact element matches, so a
        // rename of "Gift" never touches a hypothetical "Gifts".
        final now = DateTime.now();
        final rows = await (_db.select(_db.transactions)
              ..where((t) =>
                  t.tags.isNotNull() & t.userId.equals(_userId)))
            .get();
        for (final row in rows) {
          final tags = row.tags ?? const <String>[];
          if (!tags.contains(old.name)) continue;
          await (_db.update(_db.transactions)
                ..where((t) => t.id.equals(row.id)))
              .write(TransactionsCompanion(
            tags: Value([...tags.where((t) => t != old.name), tag.name]),
            lastUpdated: Value(now),
          ));
        }
      }
    });
  }

  Future<void> deleteTag(String id) async {
    final row = await (_db.select(_db.tags)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    await (_db.update(_db.tags)
          ..where(row == null ? (t) => t.id.equals(id) : _sameTag(row)))
        .write(TagsCompanion(
      isDeleted: const Value(true),
      lastUpdated: Value(DateTime.now()),
    ));
  }

  // A zero limit is "no budget": the old Clear saved one, and the web app can
  // still sync them in, and either made the overview card look populated.
  MultiSelectable<Budget> _budgetsQuery() => _db.select(_db.budgets)
    ..where((tbl) =>
        tbl.isDeleted.equals(false) &
        tbl.userId.equals(_userId) &
        tbl.limitAmount.isBiggerThanValue(0));

  Future<List<model_budget.Budget>> getBudgets() async =>
      (await _budgetsQuery().get()).map(_toBudget).toList();

  Stream<List<model_budget.Budget>> watchBudgets() =>
      _budgetsQuery().watch().map((rows) => rows.map(_toBudget).toList());

  model_budget.Budget _toBudget(Budget b) => model_budget.Budget(
        id: b.id,
        category: b.category,
        userId: b.userId ?? 'local',
        limit: b.limitAmount,
        period: b.period,
      );

  Future<void> upsertBudget(model_budget.Budget budget) async {
    // Newest first, not getSingleOrNull(): two devices can each create a
    // budget for the same category while offline (the web app could too), and
    // two live rows made that throw, so the budget could never be set again.
    final live = await (_db.select(_db.budgets)
          ..where((tbl) =>
              tbl.category.equals(budget.category) &
              tbl.period.equals(budget.period) &
              tbl.userId.equals(_userId) &
              tbl.isDeleted.equals(false))
          ..orderBy([
            (t) => OrderingTerm(
                  expression: t.lastUpdated,
                  mode: OrderingMode.desc,
                  nulls: NullsOrder.last,
                ),
          ]))
        .get();

    if (live.isEmpty) {
      await _db.into(_db.budgets).insert(BudgetsCompanion.insert(
        id: const Uuid().v4(),
        category: budget.category,
        limitAmount: budget.limit,
        period: budget.period,
        userId: Value(_userId),
        lastUpdated: Value(DateTime.now()),
      ));
      return;
    }

    await _db.transaction(() async {
      await (_db.update(_db.budgets)..where((t) => t.id.equals(live.first.id)))
          .write(BudgetsCompanion(
        limitAmount: Value(budget.limit),
        lastUpdated: Value(DateTime.now()),
      ));
      // Retire the stale duplicates (stamped, so the delete syncs): left live
      // they'd show as a second row for the category with the old limit.
      if (live.length > 1) {
        await (_db.update(_db.budgets)
              ..where((t) => t.id.isIn(live.skip(1).map((r) => r.id))))
            .write(BudgetsCompanion(
          isDeleted: const Value(true),
          lastUpdated: Value(DateTime.now()),
        ));
      }
    });
  }

  /// Clears the budget for [category]: soft-deletes every live row for it, not
  /// one — duplicates (two devices creating it offline) would otherwise leave
  /// the budget on screen after Clear. Stamped so the delete syncs.
  Future<void> deleteBudget(String category, {String period = 'monthly'}) async {
    await (_db.update(_db.budgets)
          ..where((t) =>
              t.category.equals(category) &
              t.period.equals(period) &
              t.userId.equals(_userId) &
              t.isDeleted.equals(false)))
        .write(BudgetsCompanion(
      isDeleted: const Value(true),
      lastUpdated: Value(DateTime.now()),
    ));
  }

  /// Installment plans, newest first. Progress is derived per-plan (see
  /// [model_installment.Installment]) — nothing here tracks paid rates.
  Stream<List<model_installment.Installment>> watchInstallments() {
    final query = _db.select(_db.installments)
      ..where((t) => t.isDeleted.equals(false) & t.userId.equals(_userId))
      ..orderBy([
        (t) => OrderingTerm(expression: t.startDate, mode: OrderingMode.desc),
      ]);
    return query.watch().map(
          (rows) => rows
              .map((r) => model_installment.Installment(
                    id: r.id,
                    userId: r.userId ?? 'local',
                    description: r.description,
                    totalAmount: r.totalAmount,
                    installmentCount: r.installmentCount,
                    startDate: r.startDate,
                    category: r.category,
                    accountId: r.accountId,
                    downPayment: r.downPayment,
                    schedule: r.schedule ?? const [],
                  ))
              .toList(),
        );
  }

  Future<void> upsertInstallment(model_installment.Installment plan) async {
    await _db.into(_db.installments).insert(
          InstallmentsCompanion.insert(
            id: plan.id.isEmpty ? const Uuid().v4() : plan.id,
            description: plan.description,
            totalAmount: plan.totalAmount,
            installmentCount: plan.installmentCount,
            startDate: plan.startDate,
            category: Value(plan.category),
            accountId: Value(plan.accountId),
            downPayment: Value(plan.downPayment),
            // [] and not NULL for equal rates: the push must clear the server's
            schedule: Value(plan.schedule),
            userId: Value(_userId),
            isDeleted: const Value(false),
            lastUpdated: Value(DateTime.now()),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  /// Attach [transactionId] to an installment plan, or detach it with a null
  /// [installmentId]. One field, so the whole link/unlink flow on both clients
  /// is this call.
  Future<void> linkTransactionToInstallment(
    String transactionId,
    String? installmentId,
  ) async {
    await (_db.update(_db.transactions)
          ..where((t) => t.id.equals(transactionId)))
        .write(TransactionsCompanion(
      installmentId: Value(installmentId),
      lastUpdated: Value(DateTime.now()),
    ));
  }

  /// Point the income [incomeId] at the shared expense it pays back, or detach
  /// it with a null (or empty) [expenseId], stored as null. One field, so the
  /// link/unlink flow from either side — the expense's picker or the income's —
  /// is this call.
  Future<void> linkReimbursement(String incomeId, String? expenseId) async {
    await (_db.update(_db.transactions)..where((t) => t.id.equals(incomeId)))
        .write(TransactionsCompanion(
      reimbursesId: Value((expenseId ?? '').isEmpty ? null : expenseId),
      lastUpdated: Value(DateTime.now()),
    ));
  }

  /// Point the expense [transactionId] at the tax commitment it pays
  /// (`commitmentId`, models/piva.dart), or detach it with null. The link from
  /// either side, the deadline's or the transaction's, is this call.
  Future<void> linkTransactionToCommitment(
    String transactionId,
    String? commitmentId,
  ) async {
    await (_db.update(_db.transactions)
          ..where((t) => t.id.equals(transactionId)))
        .write(TransactionsCompanion(
      taxCommitmentId:
          Value((commitmentId ?? '').isEmpty ? null : commitmentId),
      lastUpdated: Value(DateTime.now()),
    ));
  }

  Future<void> deleteInstallment(String id) async {
    await (_db.update(_db.installments)..where((t) => t.id.equals(id)))
        .write(InstallmentsCompanion(
      isDeleted: const Value(true),
      lastUpdated: Value(DateTime.now()),
    ));
  }

  /// The one live Partita IVA profile. Nothing stops sync from bringing two
  /// (two devices, each creating one offline): the newest by `lastUpdated`
  /// wins — as in [upsertBudget] — and nothing is hidden or deleted for it.
  MultiSelectable<PivaProfile> _pivaProfileQuery() =>
      _db.select(_db.pivaProfiles)
        ..where((t) => t.isDeleted.equals(false) & t.userId.equals(_userId))
        ..orderBy([
          (t) => OrderingTerm(
                expression: t.lastUpdated,
                mode: OrderingMode.desc,
                nulls: NullsOrder.last,
              ),
        ])
        ..limit(1);

  /// `null` = no profile yet.
  Stream<model_piva.PivaProfileData?> watchPivaProfile() =>
      _pivaProfileQuery().watch().map(
            (rows) => rows.isEmpty ? null : _toPivaProfile(rows.first),
          );

  Future<model_piva.PivaProfileData?> getPivaProfile() async {
    final rows = await _pivaProfileQuery().get();
    return rows.isEmpty ? null : _toPivaProfile(rows.first);
  }

  /// Saves the profile and leaves exactly one live row: the one
  /// [getPivaProfile] reads (newest `lastUpdated`, nulls last) is updated, every
  /// other live row is soft-deleted and stamped now, so the delete syncs.
  ///
  /// Reads never write, so the losers are retired here, on save. Two devices
  /// can each create a profile offline, and a loser left live may be restamped
  /// later (a backup restore, `adoptLocalData`) and come back as the newest.
  /// `web/src/pb.ts savePivaProfile` is the mirror that updates the winner and
  /// leaves the loser live — harmless on read, which is why the web is not
  /// touched; the first save from the phone retires it for both.
  ///
  /// Same load as [_pivaProfileQuery] but without its `limit(1)`: the losers
  /// are the point.
  Future<void> savePivaProfile(model_piva.PivaProfileInput input) async {
    final live = await (_db.select(_db.pivaProfiles)
          ..where((t) => t.isDeleted.equals(false) & t.userId.equals(_userId))
          ..orderBy([
            (t) => OrderingTerm(
                  expression: t.lastUpdated,
                  mode: OrderingMode.desc,
                  nulls: NullsOrder.last,
                ),
          ]))
        .get();

    final now = DateTime.now();
    final fields = PivaProfilesCompanion(
      atecoCode: Value(input.atecoCode),
      coefficient: Value(input.coefficient),
      startYear: Value(input.startYear),
      startupRate: Value(input.startupRate),
      fundType: Value(input.fundType),
      fundName: Value(input.fundName),
      subjectiveRate: Value(input.subjectiveRate),
      integrativeRate: Value(input.integrativeRate),
      minSubjective: Value(input.minSubjective),
      minIntegrative: Value(input.minIntegrative),
      inpsReduction: Value(input.inpsReduction),
      incomeCategories: Value(input.incomeCategories),
      declaredIncome: Value(input.declaredIncome),
      fundYear: Value(input.fundYear),
      under35: Value(input.under35),
      lastUpdated: Value(now),
    );

    if (live.isEmpty) {
      await _db.into(_db.pivaProfiles).insert(fields.copyWith(
            id: Value(const Uuid().v4()),
            userId: Value(_userId),
            isDeleted: const Value(false),
          ));
      return;
    }

    await _db.transaction(() async {
      await (_db.update(_db.pivaProfiles)
            ..where((t) => t.id.equals(live.first.id)))
          .write(fields);
      if (live.length > 1) {
        await (_db.update(_db.pivaProfiles)
              ..where((t) => t.id.isIn(live.skip(1).map((r) => r.id))))
            .write(PivaProfilesCompanion(
          isDeleted: const Value(true),
          lastUpdated: Value(now),
        ));
      }
    });
  }

  /// Rows without a `dueDate` sort last.
  MultiSelectable<PivaPayment> _pivaPaymentsQuery() =>
      _db.select(_db.pivaPayments)
        ..where((t) => t.isDeleted.equals(false) & t.userId.equals(_userId))
        ..orderBy([
          (t) => OrderingTerm(expression: t.dueDate, nulls: NullsOrder.last),
        ]);

  Stream<List<model_piva.PivaPaymentData>> watchPivaPayments() =>
      _pivaPaymentsQuery().watch().map(
            (rows) => rows.map(_toPivaPayment).toList(),
          );

  Future<List<model_piva.PivaPaymentData>> getPivaPayments() async =>
      (await _pivaPaymentsQuery().get()).map(_toPivaPayment).toList();

  /// Writes a whole `piva_payments` row: [id] null creates one, otherwise the
  /// row is replaced (so every field must be passed, as in [upsertInstallment]).
  /// An empty [key] is a deadline added by hand; a [paidDate] of null is unpaid.
  /// A null [dueDate] is legal — the column is nullable and the row just reads
  /// "no date" — and so is an [amount] of 0, an official "nothing due".
  ///
  /// Both days are saved at local noon, as the web does (`dayIso`): there the
  /// local and the UTC day agree, so the other client reads the same day.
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
    await _db.into(_db.pivaPayments).insert(
          PivaPaymentsCompanion.insert(
            id: id ?? const Uuid().v4(),
            userId: Value(_userId),
            key: Value(key),
            kind: Value(kind),
            label: Value(label.trim()),
            dueDate: Value(_localNoon(dueDate)),
            amount: Value(amount),
            paidDate: Value(_localNoon(paidDate)),
            note: Value(note.trim()),
            isDeleted: const Value(false),
            lastUpdated: Value(DateTime.now()),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  /// The rows of one tax commitment saved together, all or none: an empty id is
  /// a new row.
  Future<void> savePivaPayments(List<model_piva.PivaPaymentData> rows) =>
      _db.transaction(() async {
        for (final r in rows) {
          await savePivaPayment(
            id: r.id.isEmpty ? null : r.id,
            key: r.key,
            kind: r.kind,
            label: r.label,
            dueDate: r.dueDate,
            amount: r.amount,
            paidDate: r.paidDate,
            note: r.note,
          );
        }
      });

  static DateTime? _localNoon(DateTime? d) =>
      d == null ? null : DateTime(d.year, d.month, d.day, 12);

  /// Soft delete, never a physical one: a device that was offline would bring
  /// the row back. Stamped now, so the delete syncs.
  Future<void> deletePivaPayment(String id) async {
    await (_db.update(_db.pivaPayments)..where((t) => t.id.equals(id)))
        .write(PivaPaymentsCompanion(
      isDeleted: const Value(true),
      lastUpdated: Value(DateTime.now()),
    ));
  }

  /// One-shot repair: the original seed shipped with wrong Material codepoints,
  /// so default categories rendered as unrelated glyphs (Groceries=fence,
  /// Health=plane…). Rewrite only the icon where it still holds a known-bad value
  /// and bump lastUpdated so the fix push-syncs. Never touches name/colour or a
  /// category the user already re-iconed (its codepoint won't match). Idempotent.
  Future<void> _repairDefaultCategoryIcons() async {
    const legacyBad = <String, int>{
      'Groceries': 57954,
      'Transport': 57675,
      'Dining': 57924,
      'Shopping': 59600,
      'Entertainment': 58022,
      'Health': 58009,
      'Bills': 59469,
      'Salary': 57357,
      'Freelance': 59647,
      'Investments': 60232,
    };
    for (final d in _defaultCategories) {
      final legacy = legacyBad[d.name];
      if (legacy == null) continue;
      final row = await (_db.select(_db.categories)
            ..where((t) => t.id.equals('${_userId}_cat_${d.name}')))
          .getSingleOrNull();
      if (row == null || row.iconCode != legacy) continue;
      await (_db.update(_db.categories)
            ..where((t) => t.id.equals('${_userId}_cat_${d.name}')))
          .write(CategoriesCompanion(
        iconCode: Value(d.icon.codePoint),
        lastUpdated: Value(DateTime.now()),
      ));
    }
  }

  /// Which soft-deleted row of the default [name] should come back, or null when
  /// none should. [rows] are the owner's rows of one table in rowid order; [seed]
  /// is the infix FinanceService puts in its ids (`_cat_`, `_tag_`), [type] is
  /// null for tags.
  ///
  /// Nothing comes back when the default still has a live copy, or has a live row
  /// with its seeded id under a new name (the owner renamed Dining to "Eating
  /// out": reviving Dining would be a duplicate). Otherwise the owner's own
  /// `<userId><seed><name>` copy, then any seeded copy, then the oldest row.
  static String? _reviveTarget(
    List<({String id, String name, String? type, bool deleted})> rows,
    String userId,
    String seed,
    String name,
    String? type,
  ) {
    bool slot(({String id, String name, String? type, bool deleted}) r) =>
        r.name == name && r.type == type;
    if (rows.any((r) => !r.deleted && (slot(r) || r.id.endsWith('$seed$name')))) {
      return null;
    }
    final dead = rows.where((r) => r.deleted && slot(r)).toList();
    for (final want in <bool Function(String)>[
      (id) => id == '$userId$seed$name',
      (id) => id.endsWith('$seed$name'),
      (_) => true,
    ]) {
      for (final r in dead) {
        if (want(r.id)) return r.id;
      }
    }
    return null;
  }

  /// Brings back the default categories the owner lost, in place: each comes back
  /// as the soft-deleted row it was (same id, icon and colour), stamped now so
  /// last-write-wins carries it to the server. It never inserts, so it cannot add
  /// a duplicate, and a second call finds nothing to do. Returns how many came back.
  Future<int> restoreDefaultCategories() async {
    final rows = [
      for (final c in await (_db.select(_db.categories)
            ..where((t) => t.userId.equals(_userId))
            ..orderBy([
              (t) => OrderingTerm(expression: const CustomExpression<int>('rowid')),
            ]))
          .get())
        (id: c.id, name: c.name, type: c.type as String?, deleted: c.isDeleted)
    ];
    final ids = {
      for (final d in _defaultCategories)
        ?_reviveTarget(rows, _userId, '_cat_', d.name, d.type),
    };
    if (ids.isEmpty) return 0;
    await (_db.update(_db.categories)..where((t) => t.id.isIn(ids))).write(
      CategoriesCompanion(
        isDeleted: const Value(false),
        lastUpdated: Value(DateTime.now()),
      ),
    );
    return ids.length;
  }

  /// Same rule for the default tags: revive, never insert. See
  /// [restoreDefaultCategories].
  Future<int> restoreDefaultTags() async {
    final rows = [
      for (final t in await (_db.select(_db.tags)
            ..where((t) => t.userId.equals(_userId))
            ..orderBy([
              (t) => OrderingTerm(expression: const CustomExpression<int>('rowid')),
            ]))
          .get())
        (id: t.id, name: t.name, type: null as String?, deleted: t.isDeleted)
    ];
    final ids = {
      for (final d in _defaultTags)
        ?_reviveTarget(rows, _userId, '_tag_', d.name, null),
    };
    if (ids.isEmpty) return 0;
    await (_db.update(_db.tags)..where((t) => t.id.isIn(ids))).write(
      TagsCompanion(
        isDeleted: const Value(false),
        lastUpdated: Value(DateTime.now()),
      ),
    );
    return ids.length;
  }
}
