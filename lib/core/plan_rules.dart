import 'package:budgetti/core/finance_math.dart' show parseAmount;
import 'package:budgetti/models/installment.dart';

export 'package:budgetti/models/installment.dart' show maxRates;

/// Italian drops the "i" of "il" before 8 and 11: "l'8 gennaio", "l'11 gennaio",
/// but "il 15 dicembre". The list says when the next rate is due that way.
bool elidesArticle(int day) => day == 8 || day == 11;

/// Italian takes "ad" before the months that start with an a: "ad aprile", "ad
/// agosto". No English sentence has these lowercase words.
String euphonicA(String text) =>
    text.replaceAll(RegExp(r'\ba (?=a(prile|gosto))'), 'ad ');

/// What is wrong with a field of the plan form; the screen words it.
enum PlanIssue { required, invalid, notPositive, tooFew, tooMany, downTooHigh }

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

/// The down payment is optional; with one it is a number from zero up, and
/// less than the total (something must be left for the rates).
PlanIssue? downIssue(String down, String total) {
  if (down.trim().isEmpty) return null;
  final d = parseAmount(down);
  if (d == null || d < 0) return PlanIssue.invalid;
  final t = parseAmount(total);
  return t != null && t > 0 && d >= t ? PlanIssue.downTooHigh : null;
}

/// [financed] in [count] rates to the cent: the last takes what the division
/// leaves. The starting point of rates typed by hand (mirror: `splitRates` in
/// web/src/finance.ts).
List<double> splitRates(double financed, int count) {
  final cents = (financed * 100).round();
  final each = cents ~/ count;
  return [
    for (var i = 0; i < count; i++)
      (i == count - 1 ? cents - each * (count - 1) : each) / 100,
  ];
}

/// What the rates typed by hand still miss of the total less the down payment,
/// in cents; negative when they are too much, 0 when the plan adds up. A rate
/// not yet a number counts nothing (mirror: `scheduleGapCents`, finance.ts).
int scheduleGapCents(double total, double down, Iterable<double?> amounts) =>
    amounts.fold<int>(
      (total * 100).round() - (down * 100).round(),
      (left, a) => left - ((a ?? 0) * 100).round(),
    );

/// What a plan will be, from what the form holds so far: the (first) rate, how
/// many and the day of the last one. Null until the fields are numbers that
/// make a plan (the form shows dashes, never a zero). A [schedule] is the rates
/// typed by hand.
({double rate, int count, DateTime last})? planPreview({
  required String total,
  required String count,
  required DateTime start,
  String down = '',
  List<Rate> schedule = const [],
}) {
  if (totalIssue(total) != null ||
      countIssue(count) != null ||
      downIssue(down, total) != null) {
    return null;
  }
  final plan = Installment(
    id: '',
    userId: '',
    description: '',
    totalAmount: parseAmount(total)!,
    installmentCount: int.parse(count.trim()),
    startDate: start,
    downPayment: parseAmount(down) ?? 0,
    schedule: schedule,
  );
  return (
    rate: plan.rates.first.amount,
    count: plan.installmentCount,
    last: plan.endDate,
  );
}

/// The totals of the Rate screen: the plans that run, the ones that are over,
/// what is still to pay on the first and what their next rates add up to, which
/// is what a month costs unless one is scheduled [byHand].
({
  List<Installment> active,
  List<Installment> settled,
  double owed,
  double monthly,
  bool byHand,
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
    // ponytail: the next rate of each, though rates by hand need not be monthly;
    // the screen words it as "next rates" then
    monthly: active.fold<double>(0, (s, p) => s + p.nextAmount(now)),
    byHand: active.any((p) => p.isCustom),
  );
}
