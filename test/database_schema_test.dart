import 'dart:ffi';
import 'dart:io';

import 'package:budgetti/core/database/database.dart';
import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/models/transaction.dart' as model;
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart' show NativeDatabase;
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/open.dart' as sqlite3open;
import 'package:sqlite3/sqlite3.dart' as sqlite;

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

/// `transactions` as v20 shipped it, without `others_share` / `reimburses_id`.
/// The hand-built old databases below carry it, because the v21 step alters it.
// ponytail: by hand, as for the other old shapes here (drift has no "open at
// version N" without schema-dump tooling).
const _v20Transactions = 'CREATE TABLE transactions ('
    'id TEXT NOT NULL, user_id TEXT NULL, account_id TEXT NULL, '
    'to_account_id TEXT NULL, amount REAL NOT NULL, '
    'description TEXT NOT NULL, category TEXT NOT NULL, '
    "type TEXT NOT NULL DEFAULT 'expense', date INTEGER NOT NULL, "
    'tags TEXT NULL, installment_id TEXT NULL, '
    'is_deleted INTEGER NOT NULL DEFAULT 0, last_updated INTEGER NULL, '
    'PRIMARY KEY (id))';

/// `installments` as v21 shipped it, without `down_payment` / `schedule`: the
/// v22 step alters it.
const _v21Installments = 'CREATE TABLE installments (id TEXT NOT NULL, '
    'user_id TEXT NULL, description TEXT NOT NULL, total_amount REAL NOT NULL, '
    'installment_count INTEGER NOT NULL, start_date INTEGER NOT NULL, '
    'category TEXT NULL, account_id TEXT NULL, '
    'is_deleted INTEGER NOT NULL DEFAULT 0, last_updated INTEGER NULL, '
    'PRIMARY KEY (id))';

/// `piva_profiles` as v19 shipped it, without `declared_income`.
const _v19PivaProfiles = 'CREATE TABLE piva_profiles ('
    'id TEXT NOT NULL, user_id TEXT NULL, '
    "ateco_code TEXT NOT NULL DEFAULT '', "
    'coefficient REAL NOT NULL DEFAULT 0.0, '
    'start_year INTEGER NOT NULL DEFAULT 0, '
    'startup_rate INTEGER NOT NULL DEFAULT 0, '
    "fund_type TEXT NOT NULL DEFAULT '', "
    "fund_name TEXT NOT NULL DEFAULT '', "
    'subjective_rate REAL NOT NULL DEFAULT 0.0, '
    'integrative_rate REAL NOT NULL DEFAULT 0.0, '
    'min_subjective REAL NOT NULL DEFAULT 0.0, '
    'min_integrative REAL NOT NULL DEFAULT 0.0, '
    'inps_reduction INTEGER NOT NULL DEFAULT 0, '
    'income_categories TEXT NULL, '
    'is_deleted INTEGER NOT NULL DEFAULT 0, last_updated INTEGER NULL, '
    'PRIMARY KEY (id))';

void main() {
  setUpAll(_ensureSqlite);

  // The declared indexes were dead code: drift's codegen ignores a plain
  // `List<Index>` getter, and the v8 upgrade step passed an ON-clause where
  // a full CREATE statement was required (always a swallowed syntax error).
  // No install ever had an index — v15 creates them for fresh and upgrading
  // databases alike.
  test('fresh install creates every declared index', () async {
    final db = AppDatabase.forExecutor(NativeDatabase.memory());
    addTearDown(db.close);

    // Touch the database so onCreate runs.
    await db.select(db.accounts).get();

    final names = (await db.customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'index' "
      "AND name LIKE 'idx_%'",
    ).get())
        .map((r) => r.read<String>('name'))
        .toSet();

    expect(names, containsAll([
      'idx_transactions_date',
      'idx_transactions_account',
      'idx_transactions_user',
      'idx_transactions_to_account',
      'idx_pending_gmail',
      'idx_pending_status',
    ]));
  });

  // v17: the inbox needs to remember a duplicate warning the owner dismissed
  // ("No, è diversa") so the approve-time recheck doesn't flag it again. Local
  // table, so the only proof it works is upgrading a real v16-shaped database.
  test('v16 -> v17 adds duplicate_dismissed, false by default, rows intact',
      () async {
    final db = AppDatabase.forExecutor(NativeDatabase.memory(setup: (raw) {
      // ponytail: v16's pending_transactions by hand (drift has no "open at
      // version N" without schema-dump tooling); it is the shape that shipped.
      raw.execute('CREATE TABLE pending_transactions ('
          'id TEXT NOT NULL, user_id TEXT NULL, gmail_message_id TEXT NOT NULL, '
          "source TEXT NOT NULL DEFAULT 'widiba', email_subject TEXT NOT NULL, "
          'email_received_at INTEGER NOT NULL, parsed_amount REAL NOT NULL, '
          'parsed_description TEXT NOT NULL, parsed_date INTEGER NOT NULL, '
          "suggested_type TEXT NOT NULL DEFAULT 'expense', "
          'suggested_category TEXT NULL, counterparty TEXT NULL, '
          "raw_snippet TEXT NOT NULL DEFAULT '', "
          "status TEXT NOT NULL DEFAULT 'pending', created_at INTEGER NOT NULL, "
          'duplicate_of_id TEXT NULL, duplicate_score REAL NULL, '
          'PRIMARY KEY (id))');
      raw.execute(_v20Transactions);
      // A real v16 database also has categories (v17 shape: no color_slot), which
      // the v18 step alters.
      raw.execute('CREATE TABLE categories ('
          'id TEXT NOT NULL, user_id TEXT NULL, name TEXT NOT NULL, '
          'icon_code INTEGER NOT NULL, color_hex INTEGER NOT NULL, '
          'type TEXT NOT NULL, description TEXT NULL, '
          'is_deleted INTEGER NOT NULL DEFAULT 0, last_updated INTEGER NULL, '
          'PRIMARY KEY (id))');
      raw.execute('INSERT INTO pending_transactions (id, gmail_message_id, '
          'email_subject, email_received_at, parsed_amount, '
          'parsed_description, parsed_date, created_at, duplicate_of_id) '
          "VALUES ('p1', 'g1', 'subj', 1, -10, 'Coffee', 1, 1, 'tx-old')");
      raw.execute(_v21Installments);
      raw.execute('PRAGMA user_version = 16');
    }));
    addTearDown(db.close);

    final rows = await db.customSelect(
      'SELECT id, parsed_description, duplicate_of_id, duplicate_dismissed '
      'FROM pending_transactions',
    ).get();

    expect(rows, hasLength(1));
    expect(rows.single.read<String>('parsed_description'), 'Coffee');
    expect(rows.single.read<String>('duplicate_of_id'), 'tx-old');
    expect(rows.single.read<bool>('duplicate_dismissed'), isFalse);
  });

  // v18: a category keeps the palette slot it was given. The column is nullable
  // and starts NULL, so every existing row renders through the id hash until the
  // backfill assigns one.
  test('v17 -> v18 adds color_slot, NULL for every existing row, rows intact',
      () async {
    final db = AppDatabase.forExecutor(NativeDatabase.memory(setup: (raw) {
      raw.execute('CREATE TABLE categories ('
          'id TEXT NOT NULL, user_id TEXT NULL, name TEXT NOT NULL, '
          'icon_code INTEGER NOT NULL, color_hex INTEGER NOT NULL, '
          'type TEXT NOT NULL, description TEXT NULL, '
          'is_deleted INTEGER NOT NULL DEFAULT 0, last_updated INTEGER NULL, '
          'PRIMARY KEY (id))');
      raw.execute(_v20Transactions);
      raw.execute('INSERT INTO categories (id, name, icon_code, color_hex, type) '
          "VALUES ('c1', 'Groceries', 1, 2, 'expense')");
      raw.execute(_v21Installments);
      raw.execute('PRAGMA user_version = 17');
    }));
    addTearDown(db.close);

    final rows =
        await db.customSelect('SELECT id, name, color_slot FROM categories').get();

    expect(rows, hasLength(1));
    expect(rows.single.read<String>('name'), 'Groceries');
    expect(rows.single.read<int?>('color_slot'), isNull);
  });

  // v19: the Partita IVA profile and its payments live in two tables of their
  // own. Both start empty; every column but the id has a default, because the
  // server sends zeros and empty strings for what was never set.
  test('v18 -> v19 crea piva_profiles e piva_payments, righe esistenti intatte',
      () async {
    final db = AppDatabase.forExecutor(NativeDatabase.memory(setup: (raw) {
      raw.execute('CREATE TABLE categories ('
          'id TEXT NOT NULL, user_id TEXT NULL, name TEXT NOT NULL, '
          'icon_code INTEGER NOT NULL, color_hex INTEGER NOT NULL, '
          'type TEXT NOT NULL, description TEXT NULL, '
          'is_deleted INTEGER NOT NULL DEFAULT 0, last_updated INTEGER NULL, '
          'color_slot INTEGER NULL, PRIMARY KEY (id))');
      raw.execute(_v20Transactions);
      raw.execute('INSERT INTO categories (id, name, icon_code, color_hex, type, '
          "color_slot) VALUES ('c1', 'Groceries', 1, 2, 'expense', 3)");
      raw.execute(_v21Installments);
      raw.execute('PRAGMA user_version = 18');
    }));
    addTearDown(db.close);

    final cats =
        await db.customSelect('SELECT id, name, color_slot FROM categories').get();
    final tables = (await db
            .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
            .get())
        .map((r) => r.read<String>('name'))
        .toSet();

    expect(tables, containsAll(['piva_profiles', 'piva_payments']));
    expect(await db.select(db.pivaProfiles).get(), isEmpty);
    expect(await db.select(db.pivaPayments).get(), isEmpty);
    expect(cats, hasLength(1));
    expect(cats.single.read<String>('name'), 'Groceries');
    expect(cats.single.read<int?>('color_slot'), 3);

    // The id alone is a valid row: every other column falls back to its default.
    await db.customStatement("INSERT INTO piva_profiles (id) VALUES ('p')");
    await db.customStatement("INSERT INTO piva_payments (id) VALUES ('y')");
    final profile = (await db.select(db.pivaProfiles).get()).single;
    final payment = (await db.select(db.pivaPayments).get()).single;
    expect((
      profile.userId,
      profile.atecoCode,
      profile.coefficient,
      profile.startYear,
      profile.startupRate,
      profile.fundType,
      profile.fundName,
      profile.subjectiveRate,
      profile.integrativeRate,
      profile.minSubjective,
      profile.minIntegrative,
      profile.inpsReduction,
      profile.incomeCategories,
      profile.isDeleted,
      profile.lastUpdated,
    ), (null, '', 0.0, 0, false, '', '', 0.0, 0.0, 0.0, 0.0, false, null, false, null));
    expect((
      payment.userId,
      payment.key,
      payment.kind,
      payment.label,
      payment.dueDate,
      payment.amount,
      payment.paidDate,
      payment.note,
      payment.isDeleted,
      payment.lastUpdated,
    ), (null, '', '', '', null, 0.0, null, '', false, null));
  });

  // v20: the profile keeps the gross income the owner declared for the previous
  // year. The column is nullable and starts NULL (= `{}`, never asked), so every
  // profile already on a phone reads "not answered" until someone answers.
  test('v19 -> v20 aggiunge declared_income, NULL per il profilo esistente, '
      'riga intatta', () async {
    final db = AppDatabase.forExecutor(NativeDatabase.memory(setup: (raw) {
      // ponytail: v19's piva_profiles by hand (the shape that shipped, without
      // declared_income), as in the v16 test above.
      raw.execute(_v20Transactions);
      raw.execute(_v19PivaProfiles);
      raw.execute('INSERT INTO piva_profiles (id, user_id, ateco_code, '
          'coefficient, start_year, startup_rate, fund_type, fund_name, '
          'subjective_rate, integrative_rate, min_subjective, min_integrative, '
          'inps_reduction, income_categories, last_updated) '
          "VALUES ('prof', 'u', '62.01.00', 67.0, 2023, 1, 'cassa', "
          "'Cassa Test', 26.07, 4.0, 1000.0, 500.0, 0, "
          '\'["Consulting","Services"]\', 1750000000)');
      raw.execute(_v21Installments);
      raw.execute('PRAGMA user_version = 19');
    }));
    addTearDown(db.close);

    final columns = (await db
            .customSelect('PRAGMA table_info(piva_profiles)')
            .get())
        .map((r) => r.read<String>('name'))
        .toSet();
    final profile = (await db.select(db.pivaProfiles).get()).single;

    expect(columns, contains('declared_income'));
    expect(profile.declaredIncome, isNull);
    expect((
      profile.id,
      profile.userId,
      profile.atecoCode,
      profile.coefficient,
      profile.startYear,
      profile.startupRate,
      profile.fundType,
      profile.fundName,
      profile.subjectiveRate,
      profile.integrativeRate,
      profile.minSubjective,
      profile.minIntegrative,
      profile.inpsReduction,
      profile.isDeleted,
      profile.lastUpdated?.millisecondsSinceEpoch,
    ), (
      'prof', 'u', '62.01.00', 67.0, 2023, true, 'cassa', 'Cassa Test', 26.07,
      4.0, 1000.0, 500.0, false, false, 1750000000000,
    ));
    expect(profile.incomeCategories, ['Consulting', 'Services']);

    // The new column takes a write, null entries included.
    await db.update(db.pivaProfiles).write(PivaProfilesCompanion(
        declaredIncome: Value({'2025': 40000.0, '2024': null})));
    final declared =
        (await db.select(db.pivaProfiles).get()).single.declaredIncome;
    expect(declared, {'2025': 40000.0, '2024': null});
  });

  // v21: a transaction can be shared (others_share, euros the others owe) and an
  // income can pay one back (reimburses_id). Both start "not shared" / null, so
  // every row already on a phone keeps counting its whole amount.
  test('v20 -> v21 aggiunge others_share (0) e reimburses_id (NULL), riga '
      'intatta', () async {
    final db = AppDatabase.forExecutor(NativeDatabase.memory(setup: (raw) {
      raw.execute(_v20Transactions);
      raw.execute('INSERT INTO transactions (id, user_id, account_id, amount, '
          'description, category, type, date, installment_id, last_updated) '
          "VALUES ('tx', 'u', 'acc', -12.5, 'Coffee', 'Dining', 'expense', "
          "1750000000, 'plan', 1750000001)");
      raw.execute(_v21Installments);
      raw.execute('CREATE TABLE piva_profiles (id TEXT NOT NULL, PRIMARY KEY (id))');
      raw.execute('PRAGMA user_version = 20');
    }));
    addTearDown(db.close);

    final columns = (await db.customSelect('PRAGMA table_info(transactions)').get())
        .map((r) => r.read<String>('name'))
        .toSet();
    final row = (await db.select(db.transactions).get()).single;

    expect(columns, containsAll(['others_share', 'reimburses_id']));
    expect(row.othersShare, 0.0);
    expect(row.reimbursesId, isNull);
    expect((
      row.id,
      row.userId,
      row.accountId,
      row.amount,
      row.description,
      row.category,
      row.type,
      row.date.millisecondsSinceEpoch,
      row.installmentId,
      row.isDeleted,
      row.lastUpdated?.millisecondsSinceEpoch,
    ), (
      'tx', 'u', 'acc', -12.5, 'Coffee', 'Dining', 'expense', 1750000000000,
      'plan', false, 1750000001000,
    ));

    // The new columns take a write.
    await db.update(db.transactions).write(const TransactionsCompanion(
        othersShare: Value(7.5), reimbursesId: Value('exp')));
    final written = (await db.select(db.transactions).get()).single;
    expect((written.othersShare, written.reimbursesId), (7.5, 'exp'));
  });

  // v22: a plan has a down payment and, optionally, rates typed by hand. A plan
  // already on a phone starts with neither.
  test('v21 -> v22 aggiunge down_payment (0) e schedule (NULL), piano intatto',
      () async {
    final db = AppDatabase.forExecutor(NativeDatabase.memory(setup: (raw) {
      raw.execute(_v21Installments);
      // what the v23 step alters
      raw.execute(_v20Transactions);
      raw.execute('CREATE TABLE piva_profiles (id TEXT NOT NULL, PRIMARY KEY (id))');
      raw.execute('INSERT INTO installments (id, description, total_amount, '
          "installment_count, start_date) VALUES ('p', 'Divano', 1200, 12, "
          '1750000000)');
      raw.execute('PRAGMA user_version = 21');
    }));
    addTearDown(db.close);

    final row = (await db.select(db.installments).get()).single;

    expect((row.totalAmount, row.installmentCount), (1200.0, 12));
    expect((row.downPayment, row.schedule), (0.0, null));
  });

  // v23: an expense can pay a tax commitment, the profile knows Inarcassa.
  test('v22 -> v23 aggiunge tax_commitment_id (NULL), fund_year (0) e under35 '
      '(false), righe intatte', () async {
    final db = AppDatabase.forExecutor(NativeDatabase.memory(setup: (raw) {
      raw.execute(_v20Transactions);
      raw.execute("ALTER TABLE transactions ADD COLUMN others_share REAL NOT NULL DEFAULT 0.0");
      raw.execute('ALTER TABLE transactions ADD COLUMN reimburses_id TEXT NULL');
      raw.execute('INSERT INTO transactions (id, user_id, amount, description, '
          'category, date, others_share) '
          "VALUES ('tx', 'u', -652, 'Inarcassa', 'Taxes', 1750000000, 1.5)");
      raw.execute(_v19PivaProfiles);
      raw.execute('ALTER TABLE piva_profiles ADD COLUMN declared_income TEXT NULL');
      raw.execute("INSERT INTO piva_profiles (id, user_id, start_year, fund_type) "
          "VALUES ('prof', 'u', 2024, 'cassa')");
      raw.execute('PRAGMA user_version = 22');
    }));
    addTearDown(db.close);

    final t = (await db.select(db.transactions).get()).single;
    expect((t.id, t.amount, t.othersShare, t.taxCommitmentId), ('tx', -652.0, 1.5, null));
    final p = (await db.select(db.pivaProfiles).get()).single;
    expect((p.id, p.startYear, p.fundType, p.fundYear, p.under35), ('prof', 2024, 'cassa', 0, false));

    await db.update(db.transactions).write(
        const TransactionsCompanion(taxCommitmentId: Value('2026:minimi1')));
    expect((await db.select(db.transactions).get()).single.taxCommitmentId, '2026:minimi1');
  });

  // The converter and its reader. PocketBase hands a whole number back as an
  // integer with the keys sorted; the reader must take that, and anything else,
  // without ever throwing — an exception in the sync pull freezes the cursors.
  group('DeclaredIncomeConverter / declaredIncomeFromJson', () {
    const converter = DeclaredIncomeConverter();

    test('round-trips through toSql/fromSql, null entries included', () {
      final map = <String, double?>{'2025': 40000.0, '2024': null};
      final back = converter.fromSql(converter.toSql(map));

      expect(back, {'2025': 40000.0, '2024': null});
      expect(back.containsKey('2024'), isTrue);
      expect(back['2024'], isNull);
      expect(converter.toSql(<String, double?>{'2025': null}), '{"2025":null}');
      expect(converter.fromSql(converter.toSql(const {})), isEmpty);
    });

    test("reads PocketBase's sorted keys and whole integers", () {
      final read = converter.fromSql('{"2024":null,"2025":40000}');

      expect(read, {'2025': 40000.0, '2024': null});
      expect(read['2025'], isA<double>());
    });

    test('malformed text, a list, a string, an empty text read as {}', () {
      for (final text in ['[1]', '"x"', '', '{', 'null']) {
        expect(converter.fromSql(text), isEmpty, reason: text);
      }
    });

    test('declaredIncomeFromJson keeps numbers and nulls, drops the rest', () {
      expect(declaredIncomeFromJson({'2025': 'x', '2024': 1}), {'2024': 1.0});
      expect(declaredIncomeFromJson({'2025': null}), {'2025': null});
      expect(declaredIncomeFromJson({1: 5, '2024': true}), isEmpty);
      expect(declaredIncomeFromJson(const {}), isEmpty);
      expect(declaredIncomeFromJson('x'), isNull);
      expect(declaredIncomeFromJson([1]), isNull);
      expect(declaredIncomeFromJson(null), isNull);
    });
  });

  // An older build opens a NEWER database without complaint — it only rewrites
  // user_version — and leaves the newer schema in place. Installing the newer
  // build again then re-runs its upgrade steps over columns and tables that are
  // already there: "duplicate column name" and a database that never opens. Every
  // `from < N` step has to be safe to run twice.
  group('re-upgrading a database an older build had opened', () {
    /// A current (v23) database file holding one row of everything the upgrade
    /// steps touch, closed and ready to be tampered with.
    Future<File> currentDb() async {
      final dir = await Directory.systemTemp.createTemp('budgetti_downgrade_');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/db.sqlite');
      final db = AppDatabase.forExecutor(NativeDatabase(file));
      await db.into(db.accounts).insert(AccountsCompanion.insert(
          id: 'acc', userId: const Value('u'), name: 'Widiba'));
      await db.into(db.categories).insert(CategoriesCompanion.insert(
          id: 'cat', name: 'Dining', iconCode: 1, colorHex: 2, type: 'expense'));
      await db.into(db.tags).insert(
          TagsCompanion.insert(id: 'tag', name: 'Trip', colorHex: 3));
      await db.into(db.transactions).insert(TransactionsCompanion.insert(
          id: 'tx',
          userId: const Value('u'),
          accountId: const Value('acc'),
          amount: -12.5,
          description: 'Coffee',
          category: 'Dining',
          othersShare: const Value(7.5),
          taxCommitmentId: const Value('2026:minimi1'),
          date: DateTime(2026, 6, 24)));
      await db.into(db.transactions).insert(TransactionsCompanion.insert(
          id: 'back',
          userId: const Value('u'),
          accountId: const Value('acc'),
          amount: 7.5,
          description: 'Refund',
          category: 'Dining',
          type: const Value('income'),
          reimbursesId: const Value('tx'),
          date: DateTime(2026, 6, 25)));
      for (final (id, dismissed) in [('kept', true), ('plain', false)]) {
        await db.into(db.pendingTransactions).insert(
              PendingTransactionsCompanion.insert(
                id: id,
                gmailMessageId: id,
                emailSubject: 's',
                emailReceivedAt: DateTime(2026, 6, 24),
                parsedAmount: -10,
                parsedDescription: 'Coffee',
                parsedDate: DateTime(2026, 6, 24),
                createdAt: DateTime(2026, 6, 24),
                duplicateOfId: const Value('tx'),
                duplicateScore: const Value(0.8),
                duplicateDismissed: Value(dismissed),
              ),
            );
      }
      await db.into(db.pivaProfiles).insert(PivaProfilesCompanion.insert(
          id: 'prof',
          userId: const Value('u'),
          incomeCategories: Value(['Consulting', 'Services']),
          declaredIncome: Value({'2025': 40000.0, '2024': null})));
      await db.into(db.pivaPayments).insert(PivaPaymentsCompanion.insert(
          id: 'pay',
          userId: const Value('u'),
          key: const Value('imposta_saldo'),
          dueDate: Value(DateTime(2026, 6, 30, 12)),
          paidDate: const Value(null)));
      await db.close();
      return file;
    }

    void tamper(File file, void Function(sqlite.Database raw) f) {
      final raw = sqlite.sqlite3.open(file.path);
      f(raw);
      raw.dispose();
    }

    /// Opens [file] with the current build (its upgrade runs) and reads back
    /// what the steps must not have disturbed.
    Future<Map<String, Object?>> reopen(File file) async {
      final db = AppDatabase.forExecutor(NativeDatabase(file));
      final out = <String, Object?>{
        'accounts': [for (final a in await db.select(db.accounts).get()) a.name],
        'categories': [for (final c in await db.select(db.categories).get()) c.name],
        'tags': [for (final t in await db.select(db.tags).get()) t.name],
        'transactions': [
          for (final t in await db.select(db.transactions).get())
            (t.description, t.amount, t.othersShare, t.reimbursesId, t.taxCommitmentId)
        ],
        'pending': {
          for (final p in await db.select(db.pendingTransactions).get())
            p.id: (p.duplicateOfId, p.duplicateScore, p.duplicateDismissed),
        },
        'pivaProfiles': [
          for (final p in await db.select(db.pivaProfiles).get()) p.id
        ],
        // Apart from the profile record: a list inside a record compares by
        // identity, a list in a list is compared by `expect` element by element.
        'incomeCategories': [
          for (final p in await db.select(db.pivaProfiles).get())
            p.incomeCategories
        ],
        // The same for the declared map; its `null` entry is an answer, and
        // `expect` on a map checks the key is there.
        'declaredIncome': [
          for (final p in await db.select(db.pivaProfiles).get())
            p.declaredIncome
        ],
        'pivaPayments': [
          for (final p in await db.select(db.pivaPayments).get())
            (p.id, p.key, p.dueDate, p.paidDate)
        ],
      };
      await db.close();
      return out;
    }

    final intact = {
      'accounts': ['Widiba'],
      'categories': ['Dining'],
      'tags': ['Trip'],
      'transactions': [
        ('Coffee', -12.5, 7.5, null, '2026:minimi1'),
        ('Refund', 7.5, 0.0, 'tx', null),
      ],
      'pending': {'kept': ('tx', 0.8, true), 'plain': ('tx', 0.8, false)},
      'pivaProfiles': ['prof'],
      'incomeCategories': [
        ['Consulting', 'Services']
      ],
      'declaredIncome': [
        {'2025': 40000.0, '2024': null}
      ],
      'pivaPayments': [
        ('pay', 'imposta_saldo', DateTime(2026, 6, 30, 12), null)
      ],
    };

    int userVersion(File file) {
      final raw = sqlite.sqlite3.open(file.path);
      final v = raw.select('PRAGMA user_version').first.values.first as int;
      raw.dispose();
      return v;
    }

    test('v23 schema, user_version 16 (the QA-4 brick): opens, data intact',
        () async {
      final file = await currentDb();
      tamper(file, (raw) => raw.execute('PRAGMA user_version = 16'));

      expect(await reopen(file), intact);
      expect(userVersion(file), 23);
    });

    test('v23 schema, user_version 1: every step re-runs over what exists',
        () async {
      final file = await currentDb();
      tamper(file, (raw) => raw.execute('PRAGMA user_version = 1'));

      expect(await reopen(file), intact);
      expect(userVersion(file), 23);
    });

    test('v23 schema, user_version 20: the newest steps re-run over their own '
        'columns', () async {
      final file = await currentDb();
      tamper(file, (raw) => raw.execute('PRAGMA user_version = 20'));

      expect(await reopen(file), intact);
      expect(userVersion(file), 23);
    });

    // The old steps wrapped their addColumn pairs in one swallow-all try: the
    // first column already existing skipped the second, silently. A half-applied
    // step (or a downgrade past it) left the second column missing for good.
    test('a step whose first column exists still adds its second', () async {
      final file = await currentDb();
      tamper(file, (raw) {
        // duplicate_of_id stays; duplicate_score (its v10 partner) goes. So does
        // duplicate_dismissed, so that v17 is not what this test is about.
        raw.execute('ALTER TABLE pending_transactions DROP COLUMN duplicate_score');
        raw.execute(
            'ALTER TABLE pending_transactions DROP COLUMN duplicate_dismissed');
        raw.execute('PRAGMA user_version = 9');
      });

      final db = AppDatabase.forExecutor(NativeDatabase(file));
      final pending = await db.select(db.pendingTransactions).get();
      await db.close();

      final raw = sqlite.sqlite3.open(file.path);
      final columns = raw
          .select('PRAGMA table_info(pending_transactions)')
          .map((r) => r['name'] as String)
          .toSet();
      raw.dispose();
      expect(columns, containsAll(['duplicate_of_id', 'duplicate_score']));
      expect(pending.map((p) => p.id), unorderedEquals(['kept', 'plain']));
      expect(pending.map((p) => p.duplicateOfId), everyElement('tx'));
    });

    // The other side of the same change: the steps no longer swallow every error,
    // so a genuinely old database must still get each column added for real.
    test('a v2-shaped database still gets every column the old steps add',
        () async {
      final dir = await Directory.systemTemp.createTemp('budgetti_v2_');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/db.sqlite');
      tamper(file, (raw) {
        raw.execute('CREATE TABLE categories (id TEXT NOT NULL, name TEXT NOT NULL, '
            'icon_code INTEGER NOT NULL, color_hex INTEGER NOT NULL, '
            'type TEXT NOT NULL, PRIMARY KEY (id))');
        raw.execute('CREATE TABLE tags (id TEXT NOT NULL, name TEXT NOT NULL, '
            'color_hex INTEGER NOT NULL, PRIMARY KEY (id))');
        raw.execute("INSERT INTO categories VALUES ('c', 'Dining', 1, 2, 'expense')");
        raw.execute("INSERT INTO tags VALUES ('t', 'Trip', 3)");
        raw.execute('PRAGMA user_version = 2');
      });

      final db = AppDatabase.forExecutor(NativeDatabase(file));
      final cats = await db.select(db.categories).get();
      final tagRows = await db.select(db.tags).get();
      await db.close();

      expect((cats.single.name, cats.single.isDeleted, cats.single.userId),
          ('Dining', false, null));
      expect((tagRows.single.name, tagRows.single.isDeleted), ('Trip', false));
      final raw = sqlite.sqlite3.open(file.path);
      Set<String> columns(String table) => raw
          .select('PRAGMA table_info($table)')
          .map((r) => r['name'] as String)
          .toSet();
      expect(columns('categories'),
          containsAll(['description', 'user_id', 'is_deleted', 'last_updated']));
      expect(columns('tags'), containsAll(['user_id', 'is_deleted', 'last_updated']));
      expect(columns('accounts'), containsAll(['is_default', 'initial_balance_date']));
      expect(columns('transactions'),
          containsAll(['to_account_id', 'type', 'installment_id', 'others_share', 'reimburses_id']));
      expect(columns('pending_transactions'), containsAll(
          ['duplicate_of_id', 'duplicate_score', 'source', 'duplicate_dismissed']));
      raw.dispose();
    });

    test('the tables and indexes steps create survive a re-run', () async {
      final file = await currentDb();
      tamper(file, (raw) => raw.execute('PRAGMA user_version = 1'));
      await reopen(file);

      final raw = sqlite.sqlite3.open(file.path);
      final names = raw
          .select("SELECT name FROM sqlite_master WHERE type IN ('table','index')")
          .map((r) => r['name'] as String)
          .toSet();
      raw.dispose();
      expect(names, containsAll([
        'tags', 'accounts', 'transactions', 'budgets', 'pending_transactions',
        'installments', 'sync_locks', 'sync_failures',
        'piva_profiles', 'piva_payments',
        'idx_transactions_date', 'idx_pending_status',
      ]));
    });
  });

  // The stale-balance bug: accountsProvider was a FutureProvider that nothing
  // re-ran after sync. watchAccounts must re-emit when a transaction lands —
  // balances derive from transactions, not just the accounts table.
  test('watchAccounts re-emits with the new balance when a transaction lands',
      () async {
    final db = AppDatabase.forExecutor(NativeDatabase.memory());
    addTearDown(db.close);
    final service = FinanceService(db, 'user-a');

    final accounts = await service.getAccounts(); // seeds the main account
    final walletId = accounts.single.id;

    final balances = <double>[];
    final sub = service.watchAccounts().listen(
          (list) => balances.add(list.single.balance),
        );
    await emitterSettles();
    expect(balances.last, 0.0);

    await service.addTransaction(model.Transaction(
      id: 't1',
      accountId: walletId,
      amount: -42.5,
      date: DateTime(2026, 1, 1),
      description: 'coffee',
      category: 'Dining',
    ));

    await emitterSettles();
    expect(balances.last, -42.5);
    await sub.cancel();
  });
}

/// Drift streams coalesce within a microtask-ish window; give the watch a
/// beat to deliver before assertions.
Future<void> emitterSettles() => Future<void>.delayed(
      const Duration(milliseconds: 250),
    );
