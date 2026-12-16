import 'package:budgetti/models/installment.dart';
import 'package:flutter_test/flutter_test.dart';

Installment plan({
  double total = 1200,
  int count = 12,
  required DateTime start,
  double down = 0,
  List<Rate> schedule = const [],
}) =>
    Installment(
      id: 'p1',
      userId: 'u',
      description: 'Divano',
      totalAmount: total,
      installmentCount: count,
      startDate: start,
      downPayment: down,
      schedule: schedule,
    );

/// 500 € of goods: 160 down, then 140 and 200 on two days that are not a month
/// apart (mirror: web/src/finance.test.ts).
Installment uneven() => plan(
      total: 500,
      down: 160,
      count: 0,
      start: DateTime(2000),
      schedule: [
        Rate(DateTime(2027, 1, 10), 140),
        Rate(DateTime(2027, 4, 2), 200),
      ],
    );

void main() {
  group('Installment derivation', () {
    test('rate amount splits the total', () {
      expect(plan(start: DateTime(2026, 1, 10)).nextAmount(), 100);
    });

    test('nothing paid before the first due date', () {
      final p = plan(start: DateTime(2026, 8, 10));
      final now = DateTime(2026, 7, 30);
      expect(p.paidCount(now), 0);
      expect(p.remainingAmount(now), 1200);
      expect(p.nextDueDate(now), DateTime(2026, 8, 10));
      expect(p.isActive(now), isTrue);
    });

    test('the current month counts only from its due day', () {
      final p = plan(start: DateTime(2026, 1, 15));
      expect(p.paidCount(DateTime(2026, 7, 14)), 6); // Jan..Jun
      expect(p.paidCount(DateTime(2026, 7, 15)), 7); // July's rate charged
      expect(p.nextDueDate(DateTime(2026, 7, 15)), DateTime(2026, 8, 15));
    });

    test('a settled plan is inactive and has no next due date', () {
      final p = plan(start: DateTime(2025, 1, 10));
      final now = DateTime(2026, 7, 30);
      expect(p.paidCount(now), 12); // clamped, not 18
      expect(p.remainingCount(now), 0);
      expect(p.remainingAmount(now), 0);
      expect(p.isActive(now), isFalse);
      expect(p.nextDueDate(now), isNull);
      expect(p.progress(now), 1.0);
    });

    test('a day-31 plan lands on the last day of short months', () {
      final p = plan(start: DateTime(2026, 1, 31), count: 3);
      // Feb has 28 days in 2026 → the February rate is due on the 28th.
      expect(p.paidCount(DateTime(2026, 2, 27)), 1);
      expect(p.paidCount(DateTime(2026, 2, 28)), 2);
      expect(p.nextDueDate(DateTime(2026, 2, 28)), DateTime(2026, 3, 31));
      expect(p.endDate, DateTime(2026, 3, 31));
    });

    test('a 0-rate row degrades instead of dividing by zero', () {
      final p = plan(start: DateTime(2026, 1, 1), count: 0);
      expect(p.nextAmount(), 0);
      expect(p.paidCount(DateTime(2026, 7, 30)), 0);
      expect(p.progress(DateTime(2026, 7, 30)), 0);
    });

    test('a down payment is paid at once and the rates split the rest', () {
      final p = plan(
          total: 1000, down: 400, count: 3, start: DateTime(2027, 1, 10));
      final now = DateTime(2026, 12, 16);
      expect(p.nextAmount(now), 200);
      expect(p.paidAmount(now), 400);
      expect(p.remainingAmount(now), 600);
      expect(p.paidCount(now), 0); // the down payment is not a rate
      expect(p.duePayments(now), 1); // but the ledger should hold it
      expect(p.paymentCount, 4);
    });

    test('custom rates keep their own day and amount', () {
      final p = uneven();
      expect(p.isCustom, isTrue);
      expect(p.installmentCount, 2); // the schedule says, not the stored count
      expect(p.startDate, DateTime(2027, 1, 10));
      expect(p.endDate, DateTime(2027, 4, 2));

      final before = DateTime(2026, 12, 16);
      expect(p.nextAmount(before), 140);
      expect(p.remainingAmount(before), 340);
      expect(p.paidAmount(before), 160);

      final between = DateTime(2027, 3, 1);
      expect(p.paidCount(between), 1);
      expect(p.nextAmount(between), 200);
      expect(p.nextDueDate(between), DateTime(2027, 4, 2));
      expect(p.paidAmount(between), 300);

      final after = DateTime(2027, 4, 2);
      expect(p.isActive(after), isFalse);
      expect(p.remainingAmount(after), 0);
      expect(p.nextAmount(after), 200); // settled: the last one
    });

    test('a stored schedule is read by day, in order, and never throws', () {
      expect(rateScheduleFromJson(null), isNull);
      expect(rateScheduleFromJson(''), isNull);
      expect(rateScheduleFromJson(const []), isEmpty);
      final rates = rateScheduleFromJson([
        {'date': '2027-04-02', 'amount': 200},
        'junk',
        {'date': 'soon', 'amount': 1},
        {'date': '2027-01-10', 'amount': 140.5},
      ])!;
      expect([for (final r in rates) r.toJson()], [
        {'date': '2027-01-10', 'amount': 140.5},
        {'date': '2027-04-02', 'amount': 200.0},
      ]);
    });
  });
}
