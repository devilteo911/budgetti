/// What Statistiche says about itself, as pure functions: a month day by day,
/// its pace and the lamp of Previsto, the bars of where the money went, a
/// category over twelve months, a year's flow. No Flutter, no I/O; today comes
/// in. The figures themselves are still `finance_math.dart`'s (`ownView`,
/// `statsForPeriod`, `spendByMonth`): the lists these take are the **own view**,
/// applied once by the caller on a raw list (`test/stats_rules_test.dart`).
library;

import 'package:budgetti/core/finance_math.dart'
    show StatsPeriod, lastMonthKeys, monthKey, spendByMonth, statsForPeriod;
import 'package:budgetti/models/transaction.dart';

/// What a statistic counts: the money out, the money in, or what is left.
enum StatsFlow { expenses, income, net }

double _round2(double v) => (v * 100).round() / 100;

// ── A month, day by day ──────────────────────────────────────────────────

int daysOfMonth(DateTime month) => DateTime(month.year, month.month + 1, 0).day;

/// The day a month's reading stands at: today in the current month, the last
/// day of one that is over.
int readingDay(DateTime month, DateTime today) =>
    month.year == today.year && month.month == today.month
    ? today.day
    : daysOfMonth(month);

/// Days left in [month] after [today]: none once it is over (or on its last day).
int daysLeft(DateTime month, DateTime today) =>
    month.year == today.year && month.month == today.month
    ? daysOfMonth(month) - today.day
    : 0;

/// What [flow] counts on each day of [month] (index 0 is the 1st). [own] is
/// the own view; a transfer is neither an income nor an expense.
List<double> dailyAmounts(
  List<Transaction> own,
  DateTime month,
  StatsFlow flow,
) {
  final days = List<double>.filled(daysOfMonth(month), 0);
  for (final t in own) {
    if (t.date.year != month.year || t.date.month != month.month) continue;
    final v = switch (flow) {
      StatsFlow.expenses => t.isExpense ? t.amount.abs() : 0.0,
      StatsFlow.income => t.isIncome ? t.amount : 0.0,
      StatsFlow.net => t.isExpense || t.isIncome ? t.amount : 0.0,
    };
    days[t.date.day - 1] += v;
  }
  return [for (final d in days) _round2(d)];
}

/// The running total of [daily], to the cent.
List<double> runningTotal(List<double> daily) {
  var sum = 0.0;
  return [for (final d in daily) _round2(sum += d)];
}

// ── Pace ─────────────────────────────────────────────────────────────────

/// Previsto: what the month adds up to if the days left go like the days gone.
/// Unknown before the first day.
// ponytail: a straight pace, so a rent paid on the 1st reads 31 times over for
// a few days and can light Previsto early. Upgrade: pace only the spending that
// repeats, or wait for a few days of the month.
double? projectedTotal(double soFar, int day, int days) =>
    day < 1 ? null : soFar / day * days;

/// Al giorno: [soFar] over the [day] days that have gone.
double perDay(double soFar, int day) => day < 1 ? 0 : soFar / day;

/// The previous month's running total on [day]; its last one when it is
/// shorter than that (March 31st against February), 0 when it is empty.
double previousAt(List<double> previousRunning, int day) =>
    previousRunning.isEmpty
    ? 0
    : previousRunning[day.clamp(1, previousRunning.length).toInt() - 1];

/// Su novembre: how far [now] is from [before], in percent of [before]. Null
/// when [before] is nothing. Over the size of [before], so a smaller loss reads up.
double? changeVs(double now, double before) =>
    before == 0 ? null : (now - before) / before.abs() * 100;

/// The lamp of Previsto: lit only for spending, only when there is a budget,
/// only when the pace takes the month past it. Income and a net never light
/// it: a month that closes at a loss is information, not an alarm.
bool projectedOverBudget({
  required StatsFlow flow,
  required double? projected,
  required double budget,
}) =>
    flow == StatsFlow.expenses &&
    budget > 0 &&
    projected != null &&
    (projected * 100).round() > (budget * 100).round();

// ── Budget ───────────────────────────────────────────────────────────────

enum BudgetState { none, under, over }

/// [spent] against [limit]: what is left of it, or by how much it is past
/// (compared to the cent, like the Home's lamp). On the limit is under it.
({BudgetState state, double amount}) budgetLine(double spent, double limit) {
  if (limit <= 0) return (state: BudgetState.none, amount: 0);
  final over = (spent * 100).round() > (limit * 100).round();
  return (
    state: over ? BudgetState.over : BudgetState.under,
    amount: _round2((over ? spent - limit : limit - spent).abs()),
  );
}

// ── Where the money went ─────────────────────────────────────────────────

/// A row of "Dove sono andati": the amount, its share of the total, and the
/// bar, all on one scale (0..1 of the track): [fill] the dark part (up to the
/// budget), [tick] the budget's mark (null without one), [over] the orange part
/// beyond the budget.
class BreakdownRow {
  const BreakdownRow({
    required this.name,
    required this.amount,
    required this.percent,
    required this.fill,
    required this.tick,
    required this.over,
  });

  final String name;
  final double amount;
  final int percent;
  final double fill;
  final double? tick;
  final double over;
}

int percentOf(double part, double whole) =>
    whole <= 0 ? 0 : (part / whole * 100).round();

/// [totals] largest first (ties by name), each as [BreakdownRow]. The track is
/// as long as the largest of the amounts and the budgets, so a budget is always
/// on it. [total] is what the percents are of (the whole spent, not the sum of
/// [totals]: a spend with two tags counts in both).
List<BreakdownRow> breakdown(
  Map<String, double> totals,
  double total, {
  Map<String, double> budgets = const {},
}) {
  final names = totals.keys.toList()
    ..sort((a, b) {
      final c = totals[b]!.compareTo(totals[a]!);
      return c != 0 ? c : a.compareTo(b);
    });
  var scale = 0.0;
  for (final n in names) {
    final b = budgets[n] ?? 0;
    final top = totals[n]! > b ? totals[n]! : b;
    if (top > scale) scale = top;
  }
  double of(double v) => scale <= 0 ? 0 : v / scale;
  final rows = <BreakdownRow>[];
  for (final n in names) {
    final amount = totals[n]!;
    final budget = (budgets[n] ?? 0) > 0 ? budgets[n]! : null;
    rows.add(
      BreakdownRow(
        name: n,
        amount: amount,
        percent: percentOf(amount, total),
        fill: of(budget == null || amount < budget ? amount : budget),
        tick: budget == null ? null : of(budget),
        over: budget != null && amount > budget ? of(amount - budget) : 0,
      ),
    );
  }
  return rows;
}

/// The spend of [period] that carries no tag: the note under "Tag" says how
/// much of the total the tags do not account for.
double untaggedSpend(List<Transaction> own, StatsPeriod period) {
  var sum = 0.0;
  for (final t in own) {
    if (t.isExpense && period.contains(t.date) && t.tags.isEmpty) {
      sum += t.amount.abs();
    }
  }
  return _round2(sum);
}

// ── A category over twelve months ────────────────────────────────────────

/// The twelve months ending at [end] (oldest first) and what [category]
/// spent in each, zero where it spent nothing. [own] is the own view.
List<({DateTime month, double amount})> trendOf(
  List<Transaction> own,
  String category,
  DateTime end,
) {
  final keys = lastMonthKeys(12, now: end);
  final spent = spendByMonth([
    for (final t in own)
      if (t.isExpense && t.category == category) t,
  ], keys);
  return [
    for (final k in keys)
      (
        month: DateTime(
          int.parse(k.substring(0, 4)),
          int.parse(k.substring(5)),
        ),
        amount: _round2(spent[k]!),
      ),
  ];
}

double mean(Iterable<double> values) => values.isEmpty
    ? 0
    : values.fold<double>(0, (s, v) => s + v) / values.length;

// ── A year ───────────────────────────────────────────────────────────────

/// What one month took in and let out.
class MonthFlow {
  const MonthFlow(this.month, this.income, this.expense);

  /// The 1st of the month.
  final DateTime month;
  final double income;
  final double expense;
  double get net => _round2(income - expense);
}

/// The months of [year] up to the current one (all twelve once the year is
/// over), from [own], through `statsForPeriod`'s own monthly breakdown.
List<MonthFlow> yearFlows(List<Transaction> own, int year, DateTime today) {
  final by = statsForPeriod(own, StatsPeriod(year: year)).monthlyBreakdown;
  final last = year < today.year ? 12 : (year == today.year ? today.month : 0);
  return [
    for (var m = 1; m <= last; m++)
      MonthFlow(
        DateTime(year, m),
        by[monthKey(DateTime(year, m))]?['earned'] ?? 0,
        by[monthKey(DateTime(year, m))]?['spent'] ?? 0,
      ),
  ];
}

({double income, double expense, double net}) yearTotals(
  List<MonthFlow> flows,
) {
  final income = _round2(flows.fold<double>(0, (s, f) => s + f.income));
  final expense = _round2(flows.fold<double>(0, (s, f) => s + f.expense));
  return (income: income, expense: expense, net: _round2(income - expense));
}

/// "Messo da parte il 20%": the net as a percent of what came in; null when
/// nothing came in.
int? savedPercent(double income, double net) =>
    income <= 0 ? null : (net / income * 100).round();

/// The months (1…12) that closed at a loss: past, with a net below zero. The
/// month still running is never one: its salary may not have come yet.
List<int> lossMonths(List<MonthFlow> flows, DateTime today) {
  final current = DateTime(today.year, today.month);
  return [
    for (final f in flows)
      if (f.net < 0 && f.month.isBefore(current)) f.month.month,
  ];
}

/// The "Media" row: the mean month of [flows], from the first month with any
/// money in it (a ledger that starts in June has no January to average).
// ponytail: the month still running counts whole, so a year in progress reads a
// little low. Upgrade: leave the open month out once there is a closed one.
({double income, double expense, double net}) monthlyAverage(
  List<MonthFlow> flows,
) {
  final live = flows.skipWhile((f) => f.income == 0 && f.expense == 0).toList();
  return (
    income: mean(live.map((f) => f.income)),
    expense: mean(live.map((f) => f.expense)),
    net: mean(live.map((f) => f.net)),
  );
}

/// The mean of a category's twelve months, from the first with a spend in it.
double trendAverage(List<({DateTime month, double amount})> trend) =>
    mean(trend.skipWhile((e) => e.amount == 0).map((e) => e.amount));

// ── The year ruler ───────────────────────────────────────────────────────

/// The years the ruler shows, oldest first: five, ending at the current one,
/// until [selected] is further back than that: it then keeps itself two from
/// the right edge (the month ruler's rule, `rulerMonths`).
List<int> rulerYears(int selected, DateTime now) {
  final last = selected + 2 > now.year ? now.year : selected + 2;
  return [for (var i = 4; i >= 0; i--) last - i];
}

/// [year] moved by [delta], never past the current one.
int stepYear(int year, int delta, DateTime now) =>
    year + delta > now.year ? now.year : year + delta;

// ── What to read ─────────────────────────────────────────────────────────

DateTime _endOfMonth(int year, int month) =>
    DateTime(year, month + 1, 0, 23, 59, 59, 999);

/// The rows Statistiche reads for [period]: a month with the month before it
/// (the grey line), a year whole.
({DateTime start, DateTime end}) statsWindow(StatsPeriod period) {
  final m = period.month;
  return m == null
      ? (start: DateTime(period.year), end: _endOfMonth(period.year, 12))
      : (start: DateTime(period.year, m - 1), end: _endOfMonth(period.year, m));
}

/// The month a category's twelve bars end on: the month asked, or for a year
/// its last one (the current month while the year runs).
DateTime trendEnd(StatsPeriod period, DateTime now) => DateTime(
  period.year,
  period.month ?? (period.year == now.year ? now.month : 12),
);

/// The rows a category page reads: its twelve months, and so the period it asks
/// (a month, or a year up to its trend's end) with them.
({DateTime start, DateTime end}) categoryWindow(
  StatsPeriod period,
  DateTime now,
) {
  final end = trendEnd(period, now);
  return (
    start: DateTime(end.year, end.month - 11),
    end: _endOfMonth(end.year, end.month),
  );
}
