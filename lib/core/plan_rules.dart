import 'package:budgetti/core/finance_math.dart' show parseAmount;
import 'package:budgetti/models/installment.dart';

/// Italian drops the "i" of "il" before 8 and 11: "l'8 gennaio", "l'11 gennaio",
/// but "il 15 dicembre". The list says when the next rate is due that way.
bool elidesArticle(int day) => day == 8 || day == 11;

/// The most rates a plan may have: more than a mortgage's worth, and a bound
/// before the calendar arithmetic and the tick strip are asked for the moon.
const maxRates = 999;

/// What is wrong with a field of the plan form; the screen words it.
enum PlanIssue { required, invalid, notPositive, tooFew, tooMany }

/// The name must be something.
PlanIssue? nameIssue(String name) =>
    name.trim().isEmpty ? PlanIssue.required : null;

/// The total must be a number above zero (either decimal separator).
PlanIssue? totalIssue(String total) {
  final t = parseAmount(total);
  if (t == null) return PlanIssue.invalid;
  return t > 0 ? null : PlanIssue.notPositive;
}

/// The number of rates must be a whole number from 1 to [maxRates].
PlanIssue? countIssue(String count) {
  final n = int.tryParse(count.trim());
  if (n == null) return PlanIssue.invalid;
  if (n < 1) return PlanIssue.tooFew;
  return n > maxRates ? PlanIssue.tooMany : null;
}

/// What a plan will be, from what the form holds so far: the rate, how many and
/// the day of the last one. Null until the total and the count are numbers that
/// make a plan (the form shows dashes, never a zero).
({double rate, int count, DateTime last})? planPreview({
  required String total,
  required String count,
  required DateTime start,
}) {
  if (totalIssue(total) != null || countIssue(count) != null) return null;
  final n = int.parse(count.trim());
  final plan = Installment(
    id: '',
    userId: '',
    description: '',
    totalAmount: parseAmount(total)!,
    installmentCount: n,
    startDate: start,
  );
  return (rate: plan.amountPerInstallment, count: n, last: plan.endDate);
}

/// The totals of the Rate screen: the plans that run, the ones that are over,
/// what is still to pay on the first and what a month costs.
({
  List<Installment> active,
  List<Installment> settled,
  double owed,
  double monthly,
})
ratesSummary(List<Installment> plans, DateTime now) {
  final active = [
    for (final p in plans)
      if (p.isActive(now)) p,
  ];
  return (
    active: active,
    settled: [
      for (final p in plans)
        if (!p.isActive(now)) p,
    ],
    owed: active.fold<double>(0, (s, p) => s + p.remainingAmount(now)),
    monthly: active.fold<double>(0, (s, p) => s + p.amountPerInstallment),
  );
}
