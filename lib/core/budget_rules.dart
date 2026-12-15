import 'dart:math' as math;

import 'package:budgetti/core/home_rules.dart';
import 'package:budgetti/models/budget.dart';

/// The Budget screen's rules. Pure: no Flutter, no I/O, `today` comes in. The
/// widgets only draw what these return (`test/budget_rules_test.dart`). The
/// ratio itself is [budgetPace]'s, the one the Home's lamp reads, so the screen
/// and the Home cannot disagree about a budget.

/// Whole percent of the limit spent, **not clamped**: 1.04 is 104, 1.3 is 130.
/// 0 while there is no limit to measure against. It says 100 only on the limit
/// to the cent: a cent over reads 101 and a cent under 99, so the figure and the
/// lamp (`BudgetPace.over`, in cents) never disagree about the same budget.
int budgetPercent(BudgetPace p) {
  if (p.limit <= 0) return 0;
  final spent = (p.spent * 100).round();
  final limit = (p.limit * 100).round();
  if (spent == limit) return 100;
  final rounded = (spent * 100 / limit).round();
  return spent > limit ? math.max(101, rounded) : math.min(99, rounded);
}

/// What all the limits add up to and what is spent on the categories that have
/// one (spending in a category with no limit is not part of the budget): the
/// figures of the display and of the Home's budget.
///
/// ponytail: a limit whose category was deleted, or turned into an income one,
/// still counts here (the Home always did) though no row shows it; the way out
/// is to filter [budgets] by the live expense categories in both callers.
({double limit, double spent}) budgetTotals(
  Iterable<Budget> budgets,
  Map<String, double> spending,
) => (
  limit: budgets.fold<double>(0, (s, b) => s + b.limit),
  spent: budgets.fold<double>(0, (s, b) => s + (spending[b.category] ?? 0)),
);

// ── The display ───────────────────────────────────────────────────────────

/// The sentence under the display's ruler.
enum BudgetNote {
  /// No limit: nothing to say.
  none,

  /// Within the budget, more spent than an even spend would have by today.
  ahead,

  /// Within the budget, on or under the even spend.
  under,

  /// Over the budget with days of the month still ahead.
  overDaysLeft,

  /// Over the budget on the last day of the month.
  overLastDay,
}

/// What the display says of the month's budget: the inputs of its words (the
/// widget picks the copy), the lamp and the ratio, from the one [budgetPace].
class BudgetReading {
  const BudgetReading._({
    required this.pace,
    required this.lit,
    required this.daysLeft,
  });

  final BudgetPace pace;

  /// The budget lamp, [lampLit]'s answer: the Home's lamp for the same figures.
  final bool lit;

  /// Days of the month after today.
  final int daysLeft;

  /// A limit is set.
  bool get set => pace.limit > 0;

  /// The big figure, unclamped.
  int get percent => budgetPercent(pace);

  /// Over 100%, to the cent.
  bool get over => pace.over;

  /// What is left of the budget; what is beyond it once [over] (positive both
  /// ways: the words tell them apart).
  double get amount => over ? -pace.free : pace.free;

  /// Whole euros spent beyond the even spend (zero or less: on or under it).
  int get aheadEuros => pace.aheadEuros;

  BudgetNote get note => !set
      ? BudgetNote.none
      : over
      ? (daysLeft > 0 ? BudgetNote.overDaysLeft : BudgetNote.overLastDay)
      : (aheadEuros > 0 ? BudgetNote.ahead : BudgetNote.under);
}

/// [spent] of [limit] on [today]'s day of its month.
BudgetReading budgetReading(double spent, double limit, DateTime today) {
  final pace = budgetPace(spent, limit, today);
  return BudgetReading._(
    pace: pace,
    lit: lampLit(
      LampSection.budget,
      LampFacts(budgetSpent: spent, budgetLimit: limit),
      today,
    ),
    daysLeft: pace.days - today.day,
  );
}

// ── The rows ──────────────────────────────────────────────────────────────

/// How the tracked rows are ordered; the header's key toggles it.
enum BudgetOrder {
  /// The most used first.
  used,

  /// By name.
  name;

  BudgetOrder get other => this == used ? name : used;
}

/// A tracked category: its limit, what is spent on it this month and the ratio.
class BudgetLine {
  const BudgetLine._(this.category, this.pace);

  final String category;
  final BudgetPace pace;

  double get limit => pace.limit;
  double get spent => pace.spent;

  /// Whole percent, unclamped (165 for a category at 165% of its limit).
  int get percent => budgetPercent(pace);

  /// Over its limit, to the cent: the row's orange.
  bool get over => pace.over;

  /// How much of the bar is filled, 0..1 (full from 100% up).
  double get fill => pace.spentFraction;
}

/// The expense [categories] that have a limit, with what is spent on them.
/// [order] says how the rows come: the most used first (ties by name) or by name.
/// A limit of a category that is not in [categories] (an income one, a deleted
/// one) is not a row.
List<BudgetLine> budgetLines({
  required Iterable<String> categories,
  required Map<String, double> limits,
  required Map<String, double> spending,
  required DateTime today,
  BudgetOrder order = BudgetOrder.used,
}) {
  final rows = [
    for (final c in categories)
      if ((limits[c] ?? 0) > 0)
        BudgetLine._(c, budgetPace(spending[c] ?? 0, limits[c]!, today)),
  ];
  // List.sort is not stable: the name breaks a tie, and the name is all that
  // orders a by-name list, so the result never depends on the order that came in.
  rows.sort((a, b) {
    if (order == BudgetOrder.used) {
      final c = b.pace.pct.compareTo(a.pace.pct);
      if (c != 0) return c;
    }
    return _byName(a.category, b.category);
  });
  return rows;
}

/// The expense [categories] with no limit yet, by name: what "add a limit" offers.
List<String> untrackedCategories(
  Iterable<String> categories,
  Map<String, double> limits,
) => [
  for (final c in categories)
    if ((limits[c] ?? 0) <= 0) c,
]..sort(_byName);

int _byName(String a, String b) {
  final c = a.toLowerCase().compareTo(b.toLowerCase());
  return c != 0 ? c : a.compareTo(b);
}

// ── The Limite sheet ──────────────────────────────────────────────────────

/// The limit as the keypad holds it: "250", "250.5", "250.55"; nothing for a
/// category with no limit yet.
String limitEntryText(double limit) {
  if (limit <= 0) return '';
  return limit
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
}

/// What is spent this month in [category], to the cent: "A dicembre ne hai già
/// spesi 312."
double spentIn(String category, Map<String, double> spending) =>
    ((spending[category] ?? 0) * 100).round() / 100;

/// Why the typed limit cannot be saved.
enum LimitIssue { empty, notPositive }

/// What is wrong with the limit typed on the keypad, if anything: a limit is a
/// number above zero (a zero would read as a budget that is set).
LimitIssue? limitIssue(String text) {
  if (text.isEmpty) return LimitIssue.empty;
  return (double.tryParse(text) ?? 0) > 0 ? null : LimitIssue.notPositive;
}
