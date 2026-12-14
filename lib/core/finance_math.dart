/// Every derivation the dashboard, stats and charts run over a list of
/// transactions, as pure functions.
///
/// They lived inline in `providers.dart`, where the only way to exercise them
/// was to build a widget tree with a seeded database — so none of them were
/// tested, and the sign and transfer rules drifted between them. Every
/// function here takes `now` as a parameter so a test can pin the clock.
///
/// The income/expense rule is always the model's ([Transaction.isIncome] /
/// [Transaction.isExpense]): transfers are neither, and the sign decides.
/// `web/src/finance.ts` is the mirror — change one, change both.
library;

import 'package:intl/intl.dart';

import 'package:budgetti/models/account.dart';
import 'package:budgetti/models/category.dart';
import 'package:budgetti/models/transaction.dart';

const _monthKeyFormat = 'yyyy-MM';

/// A typed or captured amount in either locale, `null` when it isn't one.
///
/// `double.tryParse('1234,56')` is null (and `'1.234,56'` too), which the
/// wallet form then turned into a 0 balance. The separator that appears
/// *last* is the decimal one, so `1.234,56` and `1,234.50` both read right; a
/// group of exactly three trailing digits is thousands, anything else is
/// decimals (money never has three). A leading sign is kept.
double? parseAmount(String raw) {
  var s = raw.trim();
  final sign = s.startsWith('-') ? -1 : 1;
  if (s.startsWith('-') || s.startsWith('+')) s = s.substring(1).trimLeft();
  if (!RegExp(r'^[.,]?\d[\d.,]*$').hasMatch(s)) return null;

  final decimalAt =
      [s.lastIndexOf('.'), s.lastIndexOf(',')].reduce((a, b) => a > b ? a : b);
  final tail = s.substring(decimalAt + 1);
  final decimals = decimalAt < 0 || tail.length == 3 ? 0 : tail.length;
  // Digits with the decimal point moved by exponent: "123456e-2" parses to
  // exactly the double nearest 1234.56.
  final v = double.tryParse('${s.replaceAll(RegExp(r'[.,]'), '')}e-$decimals');
  return v == null ? null : sign * v;
}

/// JavaScript's `Math.round(x * 100) / 100`: halves go towards +∞ (-12.5 → -12),
/// where Dart's own `round()` moves them away from zero (-13).
// ponytail: twin of `_round2` in `models/piva.dart` (that file is mirrored line by
// line with piva.ts, so it keeps its own copy); merge both when a third caller appears.
double _round2(double x) {
  final v = x * 100;
  final f = v.floorToDouble();
  return (v - f >= 0.5 ? f + 1 : f) / 100;
}

/// The others' share of an expense, kept in [0, |amount|] to the cent: the
/// server rejects a negative `othersShare`, so every write path goes through
/// here. Mirror of `clampShare` in `web/src/finance.ts` — change one, change both.
double clampShare(double share, double amount) {
  if (!share.isFinite) return 0.0;
  final capped = _round2(amount.abs());
  final v = _round2(share);
  return v <= 0 ? 0.0 : (v > capped ? capped : v); // `<=`: never a -0.0
}

/// The owner's part of a row: a shared expense counts only what the others do
/// not owe, a reimbursement nothing, anything else its amount. Mirror of
/// `ownShare` in `web/src/finance.ts` — change one, change both.
double ownShare(Transaction t) {
  if (t.isExpense && t.othersShare > 0) {
    // Fully paid back or with a reimbursement surplus: 0, and never a -0.0 that formats "-0,00".
    final own = _round2(t.amount.abs() - t.othersShare);
    return own > 0 ? -own : 0.0;
  }
  if (t.isIncome && (t.reimbursesId ?? '').isNotEmpty) return 0.0;
  return t.amount;
}

/// The list every analytic reads: shared expenses at their [ownShare], every
/// row with a `reimbursesId` dropped (even when its expense is gone), the rest
/// untouched — transfers included, the very same objects. Never mutates.
///
/// Apply it **once, on a raw list**: the copy keeps `othersShare`, so a list
/// that already went through it would read a −25 row that still carries 75 as 0.
/// Mirror of `ownView` in `web/src/finance.ts` — change one, change both.
List<Transaction> ownView(List<Transaction> txns) => [
  for (final t in txns)
    if ((t.reimbursesId ?? '').isEmpty)
      t.isExpense && t.othersShare > 0 ? t.copyWith(amount: ownShare(t)) : t,
];

/// What the others owe on an expense, what came back and what is still out.
typedef Receivable = ({double owed, double received, double outstanding});

/// [expense]'s [Receivable]: `received` sums the incomes whose `reimbursesId` is
/// its id; a negative `outstanding` means more came back than was owed. [txns]
/// must be the **raw** list — [ownView] drops exactly the rows this sums.
/// Mirror of `receivable` in `web/src/finance.ts` — change one, change both.
Receivable receivable(Transaction expense, List<Transaction> txns) {
  var sum = 0.0;
  for (final t in txns) {
    if (t.isIncome && t.reimbursesId == expense.id) sum += t.amount;
  }
  final owed = _round2(expense.othersShare);
  final received = _round2(sum);
  return (owed: owed, received: received, outstanding: _round2(owed - received));
}

/// "Give up the rest" (write-off): the others' share that settles [expense]'s
/// [receivable] — what already came back, kept in [0, |amount|] to the cent.
/// [txns] must be the **raw** list, as for [receivable]. Mirror of
/// `writeOffShare` in `web/src/finance.ts` — change one, change both.
double writeOffShare(Transaction expense, List<Transaction> txns) =>
    clampShare(receivable(expense, txns).received, expense.amount);

/// "Split in N, of which I offer K", the editor's shortcut: the others owe
/// (N − 1 − K)/N of the amount; the [offered] parts the owner pays for others
/// without asking back stay in the own share. K = N − 1, or out of range, is 0.
/// Never stored. Mirror of `splitShare` in `web/src/finance.ts` — change one,
/// change both.
double splitShare(double amount, int n, {int offered = 0}) =>
    n > 1 && offered >= 0 && offered <= n - 1
        ? _round2(amount.abs() * (n - 1 - offered) / n)
        : 0.0;

/// `2026-08` for a date — the key both clients use for a month bucket.
String monthKey(DateTime d) => DateFormat(_monthKeyFormat).format(d);

/// The last [count] month keys, oldest first, ending with the month of [now].
List<String> lastMonthKeys(int count, {DateTime? now}) {
  final ref = now ?? DateTime.now();
  return List.generate(
    count,
    (i) => monthKey(DateTime(ref.year, ref.month - (count - 1) + i, 1)),
  );
}

class DashboardStats {
  final double totalBalance;
  final double monthlyIncome;
  final double monthlyExpenses;
  final double netFlow;
  final List<Transaction> recentTransactions;

  DashboardStats({
    required this.totalBalance,
    required this.monthlyIncome,
    required this.monthlyExpenses,
    required this.recentTransactions,
    required this.netFlow,
  });

  double get monthlyNetFlow => monthlyIncome - monthlyExpenses;
}

/// Balance across all wallets, this calendar month's income and expenses, the
/// rolling 30-day net flow, and the newest [recentCount] rows.
///
/// The month's totals are the owner's share ([ownView], applied here); the rows
/// and the 30-day net flow (the balance's trend) are raw — the dashboard lists a
/// 100 € dinner as 100 € beside its reimbursement.
///
/// [transactions] must be the raw list, already newest-first — the caller's
/// query orders it.
DashboardStats dashboardStats(
  List<Transaction> transactions,
  List<Account> accounts, {
  DateTime? now,
  int recentCount = 10,
}) {
  final ref = now ?? DateTime.now();
  final last30Days = ref.subtract(const Duration(days: 30));

  var monthlyIncome = 0.0;
  var monthlyExpenses = 0.0;
  for (final t in ownView(transactions)) {
    if (t.date.year == ref.year && t.date.month == ref.month) {
      if (t.isIncome) {
        monthlyIncome += t.amount;
      } else if (t.isExpense) {
        monthlyExpenses += t.amount.abs();
      }
    }
  }
  // Raw, as the balance it sits beside: how the money in the accounts moved.
  // Transfers excluded: a wallet-to-wallet move is neither, and transfers are
  // stored positive — summing them raw shows a self-transfer as growth.
  var netFlow = 0.0;
  for (final t in transactions) {
    if (t.date.isAfter(last30Days) && t.type != 'transfer') {
      netFlow += t.amount;
    }
  }

  return DashboardStats(
    totalBalance: accounts.fold(0.0, (sum, a) => sum + a.balance),
    monthlyIncome: monthlyIncome,
    monthlyExpenses: monthlyExpenses,
    netFlow: netFlow,
    recentTransactions: transactions.take(recentCount).toList(),
  );
}

/// Signed net flow per month for the last [months] months, oldest first.
/// Months with no activity are 0, not absent — the sparkline needs a slot.
List<double> monthlyNetFlow(
  List<Transaction> transactions, {
  DateTime? now,
  int months = 6,
}) {
  final keys = lastMonthKeys(months, now: now);
  final buckets = {for (final k in keys) k: 0.0};
  for (final t in transactions) {
    if (t.type == 'transfer') continue;
    final k = monthKey(t.date);
    if (buckets.containsKey(k)) buckets[k] = buckets[k]! + t.amount;
  }
  return [for (final k in keys) buckets[k]!];
}

/// Category → amount spent this calendar month. Expenses only, positive.
Map<String, double> categorySpendForMonth(
  List<Transaction> transactions, {
  DateTime? now,
}) {
  final ref = now ?? DateTime.now();
  final spend = <String, double>{};
  for (final t in transactions) {
    if (t.date.year != ref.year || t.date.month != ref.month) continue;
    if (!t.isExpense) continue;
    spend[t.category] = (spend[t.category] ?? 0) + t.amount.abs();
  }
  return spend;
}

/// Month key → amount spent, restricted to [months] and pre-zeroed so the
/// trend chart has a bar for every month in the window.
Map<String, double> spendByMonth(
  List<Transaction> transactions,
  List<String> months,
) {
  final map = {for (final m in months) m: 0.0};
  for (final t in transactions) {
    final k = monthKey(t.date);
    if (map.containsKey(k)) map[k] = map[k]! + t.amount.abs();
  }
  return map;
}

class StatsPeriod {
  final int year;
  final int? month;

  StatsPeriod({required this.year, this.month});

  /// Whether a row falls inside this period. A null [month] means the year.
  bool contains(DateTime date) =>
      date.year == year && (month == null || date.month == month);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StatsPeriod &&
          runtimeType == other.runtimeType &&
          year == other.year &&
          month == other.month;

  @override
  int get hashCode => year.hashCode ^ month.hashCode;
}

class StatsData {
  final Map<String, double> categoryTotals;

  /// Can sum above [totalExpenses]: a transaction carrying several tags counts
  /// once per tag.
  final Map<String, double> tagTotals;
  final Map<String, Map<String, double>> monthlyBreakdown;
  final double totalExpenses;

  StatsData({
    required this.categoryTotals,
    required this.tagTotals,
    required this.monthlyBreakdown,
    required this.totalExpenses,
  });
}

/// How many days [period] has run: to today (inclusive) while it is still
/// going, its full length once it is over. The divisor for a daily average —
/// a flat 365 understated the running year by however much of it is left.
///
/// Counted on `DateTime.utc` dates: a local `difference().inDays` across a DST
/// change is a day short.
int daysInPeriod(StatsPeriod period, {DateTime? now}) {
  final ref = now ?? DateTime.now();
  final start = DateTime.utc(period.year, period.month ?? 1, 1);
  final end = period.month == null
      ? DateTime.utc(period.year + 1, 1, 1)
      : DateTime.utc(period.year, period.month! + 1, 1);
  final tomorrow = DateTime.utc(ref.year, ref.month, ref.day + 1);
  final upTo =
      tomorrow.isAfter(start) && tomorrow.isBefore(end) ? tomorrow : end;
  return upTo.difference(start).inDays;
}

/// Category, tag and per-month totals for the rows of [period].
///
/// Filters by [period] itself rather than trusting the caller's query, which
/// fetches a whole year even when a single month is selected.
StatsData statsForPeriod(List<Transaction> transactions, StatsPeriod period) {
  final categoryTotals = <String, double>{};
  final tagTotals = <String, double>{};
  final monthlyBreakdown = <String, Map<String, double>>{};
  var totalExpenses = 0.0;

  for (final t in transactions) {
    if (!period.contains(t.date)) continue;

    if (t.isExpense) {
      final spent = t.amount.abs();
      categoryTotals[t.category] = (categoryTotals[t.category] ?? 0) + spent;
      for (final tag in t.tags) {
        tagTotals[tag] = (tagTotals[tag] ?? 0) + spent;
      }
      totalExpenses += spent;
    }

    final bucket = monthlyBreakdown.putIfAbsent(
      monthKey(t.date),
      () => {'earned': 0.0, 'spent': 0.0},
    );
    if (t.isIncome) {
      bucket['earned'] = bucket['earned']! + t.amount;
    } else if (t.isExpense) {
      bucket['spent'] = bucket['spent']! + t.amount.abs();
    }
  }

  return StatsData(
    categoryTotals: categoryTotals,
    tagTotals: tagTotals,
    monthlyBreakdown: monthlyBreakdown,
    totalExpenses: totalExpenses,
  );
}

enum ChartGranularity { daily, weekly, monthly }

class ChartDataPoint {
  final DateTime label;
  final double amount;

  ChartDataPoint(this.label, this.amount);
}

/// Per-bucket trend series, split by sign. Scoped stats modes plot one of the
/// two; "all" overlays both — a single abs() series would mash income and
/// expenses into "money moved", which says nothing.
class ChartSeries {
  final List<ChartDataPoint> expenses;
  final List<ChartDataPoint> income;

  ChartSeries({required this.expenses, required this.income});

  bool get isEmpty => expenses.isEmpty && income.isEmpty;
}

/// Start of the bucket a date falls in, at the given granularity. Weeks start
/// on Monday.
DateTime bucketStart(DateTime date, ChartGranularity granularity) =>
    switch (granularity) {
      ChartGranularity.daily => DateTime(date.year, date.month, date.day),
      ChartGranularity.weekly => DateTime(
        date.year,
        date.month,
        date.day - (date.weekday - 1),
      ),
      ChartGranularity.monthly => DateTime(date.year, date.month, 1),
    };

/// Expense and income series over [period], bucketed and sorted oldest first.
ChartSeries chartSeries(
  List<Transaction> transactions,
  StatsPeriod period,
  ChartGranularity granularity,
) {
  final expenseBuckets = <DateTime, double>{};
  final incomeBuckets = <DateTime, double>{};

  for (final t in transactions) {
    if (!period.contains(t.date)) continue;
    // Transfers are stored positive and would land in the income series.
    if (t.amount == 0 || t.type == 'transfer') continue;
    final key = bucketStart(t.date, granularity);
    final buckets = t.amount < 0 ? expenseBuckets : incomeBuckets;
    buckets[key] = (buckets[key] ?? 0) + t.amount.abs();
  }

  List<ChartDataPoint> sorted(Map<DateTime, double> buckets) {
    final keys = buckets.keys.toList()..sort();
    return [for (final k in keys) ChartDataPoint(k, buckets[k]!)];
  }

  return ChartSeries(
    expenses: sorted(expenseBuckets),
    income: sorted(incomeBuckets),
  );
}

/// The category a new [type] transaction starts on: the one the newest
/// transaction of that type used — the owner's habit — else the first category
/// of the type. Null when the type has none (a transfer).
///
/// A newest transaction filed under something that is not a category of that
/// type any more (deleted, the 'Uncategorized' placeholder, a legacy row on an
/// income category) falls back to the first category; it does not reach for an
/// older transaction, so the default never depends on how far back the list
/// goes. [txsNewestFirst] is the order the ledger streams them in.
String? defaultCategoryFor(
  String type,
  List<Category> categories,
  List<Transaction> txsNewestFirst,
) {
  final ofType = categories.where((c) => c.type == type).toList();
  if (ofType.isEmpty) return null;
  final last = txsNewestFirst.where((t) => t.type == type).firstOrNull;
  if (last != null && ofType.any((c) => c.name == last.category)) {
    return last.category;
  }
  return ofType.first.name;
}
