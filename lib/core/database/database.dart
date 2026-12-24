import 'dart:convert';
import 'package:budgetti/models/installment.dart'
    show Rate, rateScheduleFromJson;
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:meta/meta.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'dart:io';

part 'database.g.dart';

// Converters
class ListStringConverter extends TypeConverter<List<String>, String> {
  const ListStringConverter();
  @override
  List<String> fromSql(String fromDb) {
    try {
      if (fromDb.isEmpty) return [];
      return List<String>.from(json.decode(fromDb));
    } catch (e) {
      return [];
    }
  }

  @override
  String toSql(List<String> value) {
    return json.encode(value);
  }
}

/// The one reader of a `declaredIncome` json value, whatever hands it over: the
/// column converter, the PocketBase pull and the backup import. It NEVER throws:
/// an exception inside the pull's `applyRemotes` marks the collection failed and
/// freezes both sync cursors for good, so a malformed value has to degrade to
/// "nothing", not to an error.
///
/// A non-`Map` (`null`, a list, a string…) gives `null`. From a map every entry
/// whose key is a `String` is kept when its value is a `num` — read through `num`
/// because PocketBase hands a whole number back as an integer (`40000`, not
/// `40000.0`) and a `jsonDecode`d map is not a `Map<String, double?>` — or `null`
/// (an answer: "derive it from the ledger"); any other entry is dropped.
Map<String, double?>? declaredIncomeFromJson(Object? v) {
  if (v is! Map) return null;
  final out = <String, double?>{};
  for (final e in v.entries) {
    final k = e.key, x = e.value;
    if (k is! String) continue;
    if (x == null) {
      out[k] = null;
    } else if (x is num) {
      out[k] = x.toDouble();
    }
  }
  return out;
}

/// `declaredIncome` as JSON text. Malformed text reads as `{}`, never an
/// exception; [toSql] keeps the `null` values (`{"2025":null}`), which are answers.
class DeclaredIncomeConverter
    extends TypeConverter<Map<String, double?>, String> {
  const DeclaredIncomeConverter();
  @override
  Map<String, double?> fromSql(String fromDb) {
    try {
      return declaredIncomeFromJson(json.decode(fromDb)) ?? const {};
    } catch (e) {
      return const {};
    }
  }

  @override
  String toSql(Map<String, double?> value) {
    return json.encode(value);
  }
}

/// `Installments.schedule` as JSON text, the rates typed by hand. Malformed
/// text reads as none, never an exception.
class RateScheduleConverter extends TypeConverter<List<Rate>, String> {
  const RateScheduleConverter();
  @override
  List<Rate> fromSql(String fromDb) {
    try {
      return rateScheduleFromJson(json.decode(fromDb)) ?? const [];
    } catch (e) {
      return const [];
    }
  }

  @override
  String toSql(List<Rate> value) => json.encode(value);
}

// Tables

class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().nullable()();
  TextColumn get name => text()();
  IntColumn get iconCode => integer()();
  IntColumn get colorHex => integer()();
  TextColumn get type => text()(); // 'income' or 'expense'
  TextColumn get description => text().nullable()();

  /// The palette slot (0–7) the category was given once and keeps: its colour is
  /// stored, not recomputed from its neighbours. NULL = not assigned (or not
  /// synced) yet; rendering then falls back to the id hash. Only expense rows get
  /// one. On the wire it is `colorSlot` = slot + 1, 0 meaning unset (PocketBase
  /// number fields have no null).
  IntColumn get colorSlot => integer().nullable()();

  // Sync fields
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get lastUpdated => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Tags extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().nullable()();
  TextColumn get name => text()();
  IntColumn get colorHex => integer()();

  // Sync fields
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get lastUpdated => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Accounts extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().nullable()();
  TextColumn get name => text()();
  RealColumn get balance => real().withDefault(const Constant(0.0))();
  TextColumn get currency => text().withDefault(const Constant('EUR'))();
  TextColumn get providerName => text().nullable()();

  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  DateTimeColumn get initialBalanceDate => dateTime().nullable()();

  // Sync fields
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get lastUpdated => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Transactions extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().nullable()();
  TextColumn get accountId => text().nullable()();
  TextColumn get toAccountId => text().nullable()();
  RealColumn get amount => real()();
  TextColumn get description => text()();
  TextColumn get category => text()();
  TextColumn get type => text().withDefault(
    const Constant('expense'),
  )(); // 'income', 'expense', or 'transfer'
  DateTimeColumn get date => dateTime()();
  TextColumn get tags => text().map(const ListStringConverter()).nullable()();

  /// Id of the [Installments] plan this charge pays a rate of, null otherwise.
  /// Not a real FK: rows arrive from sync in any order, so referential
  /// integrity is enforced nowhere and a dangling id just reads as unlinked.
  TextColumn get installmentId => text().nullable()();

  /// Euros the others owe on this expense (a shared bill the owner paid in
  /// full), positive; `0` = not shared. Meaningful only on `type = 'expense'`,
  /// 0 on every other type. The analytics count `|amount| − othersShare`.
  RealColumn get othersShare => real().withDefault(const Constant(0.0))();

  /// Id of the shared expense this income pays back, null = not a
  /// reimbursement. Meaningful only on an income. Not a real FK, for the same
  /// reason as [installmentId]: rows arrive from sync in any order.
  TextColumn get reimbursesId => text().nullable()();

  /// The tax commitment this expense pays (`commitmentId` in models/piva.dart,
  /// `<year>:<slot>` or the id of a deadline added by hand), null = none.
  /// Meaningful only on an expense. Not a real FK: a commitment is derived.
  TextColumn get taxCommitmentId => text().nullable()();

  // Sync fields
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get lastUpdated => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Budgets extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().nullable()();
  TextColumn get category => text()();
  RealColumn get limitAmount => real()();
  TextColumn get period => text()(); // 'monthly', 'weekly', etc.

  // Sync fields
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get lastUpdated => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// An installment plan ("pagamento a rate"): a fixed total, an optional
/// [downPayment], and the rest in N equal monthly charges starting at
/// [startDate] or in the rates of [schedule].
///
/// ponytail: progress is derived, not stored — no per-rate row and no
/// generated transactions. The real charges already arrive from bank capture,
/// so materialising them here would double-count. See `models/installment.dart`
/// for the derivation (paid / remaining / next due).
class Installments extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().nullable()();
  TextColumn get description => text()();
  RealColumn get totalAmount => real()();
  IntColumn get installmentCount => integer()();
  DateTimeColumn get startDate => dateTime()(); // date of the first rate
  TextColumn get category => text().nullable()();
  TextColumn get accountId => text().nullable()();

  /// Paid at the purchase, never a rate; `0` = none.
  RealColumn get downPayment => real().withDefault(const Constant(0.0))();

  /// The rates typed by hand; NULL (never known here) or empty = equal monthly
  /// rates.
  TextColumn get schedule =>
      text().map(const RateScheduleConverter()).nullable()();

  // Sync fields
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get lastUpdated => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// The Partita IVA (regime forfettario) profile: the one live row of figures
/// the accountant gave, mirroring the web Ledger's `piva_profile` collection.
///
/// Tax, contributions and deadlines are derived at read time from this row
/// and the ledger — they are never stored. There is no constraint
/// between this table and [PivaPayments] (no FK, no unique key): sync delivers
/// rows in any order, so a payment can land before the profile.
class PivaProfiles extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().nullable()();
  TextColumn get atecoCode => text().withDefault(const Constant(''))();
  RealColumn get coefficient => real().withDefault(const Constant(0.0))();
  IntColumn get startYear => integer().withDefault(const Constant(0))();
  BoolColumn get startupRate => boolean().withDefault(const Constant(false))();
  TextColumn get fundType => text().withDefault(const Constant(''))();
  TextColumn get fundName => text().withDefault(const Constant(''))();
  RealColumn get subjectiveRate => real().withDefault(const Constant(0.0))();
  RealColumn get integrativeRate => real().withDefault(const Constant(0.0))();
  RealColumn get minSubjective => real().withDefault(const Constant(0.0))();
  RealColumn get minIntegrative => real().withDefault(const Constant(0.0))();
  BoolColumn get inpsReduction =>
      boolean().withDefault(const Constant(false))();
  TextColumn get incomeCategories =>
      text().map(const ListStringConverter()).nullable()();

  /// What the owner declared as the compensi of a concluded year:
  /// `{ "<four-digit year>": number >= 0 | null }`. A number is the compensi of
  /// that year (integrativo not included), `null` means
  /// "derive it from the ledger" (asked and answered), an absent key means
  /// "never asked". A NULL column reads as `{}`.
  TextColumn get declaredIncome =>
      text().map(const DeclaredIncomeConverter()).nullable()();

  /// Year of enrolment in Inarcassa (0 = not said) and whether the under-35
  /// reduction applies; read only when [fundType] is `inarcassa`.
  IntColumn get fundYear => integer().withDefault(const Constant(0))();
  BoolColumn get under35 => boolean().withDefault(const Constant(false))();

  // Sync fields
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get lastUpdated => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One Partita IVA deadline that has an official amount or a payment, mirroring
/// the web Ledger's `piva_payments` collection. Estimates are not stored here;
/// a row with the same [key] replaces the estimate for that deadline.
class PivaPayments extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().nullable()();
  TextColumn get key => text().withDefault(const Constant(''))();
  TextColumn get kind => text().withDefault(const Constant(''))();
  TextColumn get label => text().withDefault(const Constant(''))();
  DateTimeColumn get dueDate => dateTime().nullable()();
  RealColumn get amount => real().withDefault(const Constant(0.0))();
  DateTimeColumn get paidDate => dateTime().nullable()();
  TextColumn get note => text().withDefault(const Constant(''))();

  // Sync fields
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get lastUpdated => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Draft transactions awaiting review — captured from Widiba bank emails or
/// Revolut or PayPal Android notifications. [source] distinguishes them so the
/// inbox resolves the correct wallet on approval. The row is kept after
/// approval/rejection so [gmailMessageId] acts as a permanent
/// de-duplication ledger across re-syncs.
class PendingTransactions extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().nullable()();
  TextColumn get gmailMessageId => text()();
  TextColumn get source =>
      text().withDefault(const Constant('widiba'))(); // widiba | revolut | paypal
  TextColumn get emailSubject => text()();
  DateTimeColumn get emailReceivedAt => dateTime()();

  RealColumn get parsedAmount => real()(); // signed: negative = expense
  TextColumn get parsedDescription => text()();
  DateTimeColumn get parsedDate => dateTime()();
  TextColumn get suggestedType =>
      text().withDefault(const Constant('expense'))(); // income/expense/transfer/undecided
  TextColumn get suggestedCategory => text().nullable()();
  TextColumn get counterparty => text().nullable()();
  TextColumn get rawSnippet => text().withDefault(const Constant(''))();

  TextColumn get status =>
      text().withDefault(const Constant('pending'))(); // pending/approved/rejected
  DateTimeColumn get createdAt => dateTime()();

  // Possible-duplicate flag: id of the existing transaction this draft seems
  // to repeat, with the heuristic confidence. Cleared when the user says
  // "it's a different one".
  TextColumn get duplicateOfId => text().nullable()();
  RealColumn get duplicateScore => real().nullable()();

  // The owner said "No, it's a different one" to the warning: the approve-time
  // recheck must not flag this draft again.
  BoolColumn get duplicateDismissed =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Cross-isolate mutex for PocketBase sync (one row, id `pb_sync`).
/// `PocketBaseSyncService._isSyncing` is instance-local, but the workmanager
/// task builds its own service instance — a background and a foreground sync
/// can then interleave, with the stale body clobbering newer server rows and
/// the slower run overwriting the fresh cursor. The claim is a guarded
/// `UPDATE … WHERE running = 0 OR acquired_at < now − 15 min`, so a crashed
/// holder is taken over rather than deadlocking syncs until reinstall.
class SyncLocks extends Table {
  TextColumn get id => text()();
  BoolColumn get running => boolean().withDefault(const Constant(false))();
  DateTimeColumn get acquiredAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Per-row push failure ledger feeding dead-lettering (roadmap batch 3,
/// item 5): after [PocketBaseSyncService._maxPushAttempts] attempts a row the
/// server will never accept is set aside so the cursor can pass it, instead of
/// re-pushing everything newer than it on every sync, forever. Keyed by
/// (collection, record id); the lastUpdated it failed at rides along, so an
/// edit that restamps the row clears its slate (the counter resets on
/// mismatch) — a dead-letter is about the row *version*, not the row.
class SyncFailures extends Table {
  TextColumn get collection => text()();
  TextColumn get recordId => text()();
  IntColumn get lastUpdatedMs => integer().withDefault(const Constant(0))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().withDefault(const Constant(''))();
  DateTimeColumn get lastAttemptAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {collection, recordId};
}

@DriftDatabase(
  tables: [
    Categories,
    Tags,
    Accounts,
    Transactions,
    Budgets,
    Installments,
    PivaProfiles,
    PivaPayments,
    PendingTransactions,
    SyncLocks,
    SyncFailures,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// In-memory executor for tests (no file I/O, no platform plugins).
  @visibleForTesting
  AppDatabase.forExecutor(super.e);

  /// Every transaction takes SQLite's write lock before anything else. One that
  /// read first and wrote later would not get the `busy_timeout` wait of
  /// [_openConnection]: SQLite only waits for a lock at the start, and fails an
  /// upgrade from reading to writing at once. Drift has no `BEGIN IMMEDIATE`, so
  /// a write that touches no row stands in for it.
  @override
  Future<T> transaction<T>(
    Future<T> Function() action, {
    bool requireNew = false,
  }) =>
      super.transaction(() async {
        await customStatement('UPDATE sync_locks SET running = running WHERE 0');
        return action();
      }, requireNew: requireNew);

  @override
  int get schemaVersion => 23; // v23: transactions.tax_commitment_id, piva_profiles.fund_year + under35

  /// Every index the schema declares, as full CREATE statements. Drift's
  /// codegen only picks up `@TableIndex` annotations — the plain
  /// `List<Index> get indexes` getters these used to live in were ignored, so
  /// fresh installs had none. (The old v8 upgrade step never created them
  /// either: `Index()` takes a full CREATE statement, but it was handed only
  /// the `ON …` tail, which is a syntax error that the swallow-all catch
  /// around it hid — no install ever had these.)
  static const List<(String, String)> _indexes = [
    (
      'idx_transactions_date',
      'CREATE INDEX IF NOT EXISTS idx_transactions_date ON transactions (date DESC)',
    ),
    (
      'idx_transactions_account',
      'CREATE INDEX IF NOT EXISTS idx_transactions_account ON transactions (account_id)',
    ),
    (
      'idx_transactions_user',
      'CREATE INDEX IF NOT EXISTS idx_transactions_user ON transactions (user_id)',
    ),
    // Transfer-destination balance aggregation filters on to_account_id.
    (
      'idx_transactions_to_account',
      'CREATE INDEX IF NOT EXISTS idx_transactions_to_account ON transactions (to_account_id)',
    ),
    (
      'idx_pending_gmail',
      'CREATE INDEX IF NOT EXISTS idx_pending_gmail ON pending_transactions (gmail_message_id)',
    ),
    (
      'idx_pending_status',
      'CREATE INDEX IF NOT EXISTS idx_pending_status ON pending_transactions (status)',
    ),
  ];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // No seeding here. Defaults are owned by FinanceService._ensureUserDefaults,
    // which stamps `userId` and derives ids from it. The seeders that used to
    // live here wrote userId-less rows under a different id scheme, so the two
    // sets never deduped against each other and every default showed up twice.
    onCreate: (Migrator m) async {
      await m.createAll();
      for (final (name, stmt) in _indexes) {
        await m.createIndex(Index(name, stmt));
      }
    },
    // Every step below must be safe to run twice. An older build opens a newer
    // database without complaint — it only rewrites user_version — and leaves the
    // newer schema in place, so upgrading again re-runs steps over columns and
    // tables that already exist. (createTable and the index statements are
    // IF NOT EXISTS; adding a column is what has to be checked.)
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.createTable(tags);
      }
      if (from < 3) {
        await _addColumnIfMissing(m, categories, categories.description);
      }
      if (from < 4) {
        await _addColumnIfMissing(m, categories, categories.userId);
        await _addColumnIfMissing(m, tags, tags.userId);
      }
      if (from < 5) {
        // Add new tables
        await m.createTable(accounts);
        await m.createTable(transactions);
        await m.createTable(budgets);

        // Add sync columns to existing tables
        await _addColumnIfMissing(m, categories, categories.isDeleted);
        await _addColumnIfMissing(m, categories, categories.lastUpdated);
        await _addColumnIfMissing(m, tags, tags.isDeleted);
        await _addColumnIfMissing(m, tags, tags.lastUpdated);
      }
      if (from < 6) {
        await _addColumnIfMissing(m, accounts, accounts.isDefault);
        await _addColumnIfMissing(m, accounts, accounts.initialBalanceDate);
      }
      if (from < 7) {
        await _addColumnIfMissing(m, transactions, transactions.toAccountId);
        await _addColumnIfMissing(m, transactions, transactions.type);
      }
      // (v8's index creation never worked — see [_indexes]; v15 creates them.)
      if (from < 9) {
        await m.createTable(pendingTransactions);
      }
      if (from < 10) {
        await _addColumnIfMissing(
            m, pendingTransactions, pendingTransactions.duplicateOfId);
        await _addColumnIfMissing(
            m, pendingTransactions, pendingTransactions.duplicateScore);
      }
      if (from < 11) {
        await _addColumnIfMissing(
            m, pendingTransactions, pendingTransactions.source);
      }
      // (v12 used to soft-delete duplicate seeded defaults here. It is gone on
      // purpose: an upgrade must never hide a row. Its deletions carried a fresh
      // stamp, so they won last-write-wins and travelled to every device, and on
      // 2026-09-30 one run left five categories with no live copy at all. The
      // lists collapse duplicates on read instead — see FinanceService.)
      if (from < 13) {
        await m.createTable(installments);
      }
      if (from < 14) {
        await _addColumnIfMissing(m, transactions, transactions.installmentId);
      }
      if (from < 15) {
        for (final (name, stmt) in _indexes) {
          await m.createIndex(Index(name, stmt));
        }
      }
      if (from < 16) {
        await m.createTable(syncLocks);
        await m.createTable(syncFailures);
      }
      if (from < 17) {
        await _addColumnIfMissing(
            m, pendingTransactions, pendingTransactions.duplicateDismissed);
      }
      if (from < 18) {
        await _addColumnIfMissing(m, categories, categories.colorSlot);
      }
      if (from < 19) {
        await m.createTable(pivaProfiles);
        await m.createTable(pivaPayments);
      }
      if (from < 20) {
        await _addColumnIfMissing(m, pivaProfiles, pivaProfiles.declaredIncome);
      }
      if (from < 21) {
        await _addColumnIfMissing(m, transactions, transactions.othersShare);
        await _addColumnIfMissing(m, transactions, transactions.reimbursesId);
      }
      if (from < 22) {
        await _addColumnIfMissing(m, installments, installments.downPayment);
        await _addColumnIfMissing(m, installments, installments.schedule);
      }
      if (from < 23) {
        await _addColumnIfMissing(m, transactions, transactions.taxCommitmentId);
        await _addColumnIfMissing(m, pivaProfiles, pivaProfiles.fundYear);
        await _addColumnIfMissing(m, pivaProfiles, pivaProfiles.under35);
      }
    },
  );

  /// `ALTER TABLE … ADD COLUMN`, unless the table already has the column.
  Future<void> _addColumnIfMissing(
    Migrator m,
    TableInfo table,
    GeneratedColumn column,
  ) async {
    final have =
        await customSelect('PRAGMA table_info(${table.actualTableName})').get();
    if (have.any((r) => r.read<String>('name') == column.name)) return;
    await m.addColumn(table, column);
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'db.sqlite'));
    // The background tasks open this file too, each on its own connection. By
    // default SQLite fails at once ("database is locked") when another one is
    // writing; wait for it instead. Set here, not in `beforeOpen`: opening the
    // file already reads and writes the schema version.
    return NativeDatabase.createInBackground(
      file,
      setup: (db) => db.execute('PRAGMA busy_timeout = 5000'),
    );
  });
}
