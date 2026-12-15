import 'package:budgetti/core/plan_rules.dart';
import 'package:budgetti/models/installment.dart';
import 'package:flutter_test/flutter_test.dart';

/// What the plan form says before anything is saved, and the one Italian
/// grammar rule the list needs ("il 15 dic", but "l'11 gen").
void main() {
  group('elidesArticle', () {
    test('only 8 and 11 take l\'', () {
      expect(
        [
          for (var d = 1; d <= 31; d++)
            if (elidesArticle(d)) d,
        ],
        [8, 11],
      );
    });
  });

  group('planPreview', () {
    final start = DateTime(2026, 3, 15);

    test('a rate and the month of the last one, from what is typed', () {
      final p = planPreview(total: '1080', count: '12', start: start)!;
      expect(p.rate, 90);
      expect(p.count, 12);
      expect(p.last, DateTime(2027, 2, 15));
    });

    test('either decimal separator, and thousands', () {
      expect(
        planPreview(total: '2.299,20', count: '24', start: start)!.rate,
        closeTo(95.8, 1e-9),
      );
      expect(
        planPreview(total: '2,299.20', count: '24', start: start)!.rate,
        closeTo(95.8, 1e-9),
      );
      expect(
        planPreview(total: '100,5', count: '2', start: start)!.rate,
        closeTo(50.25, 1e-9),
      );
    });

    test('nothing until the total and the rates make a plan', () {
      for (final (total, count) in [
        ('', '12'),
        ('1080', ''),
        ('abc', '12'),
        ('0', '12'),
        ('-5', '12'),
        ('1080', '0'),
        ('1080', '1.5'),
      ]) {
        expect(
          planPreview(total: total, count: count, start: start),
          isNull,
          reason: '"$total" in "$count"',
        );
      }
    });

    test('no more rates than a plan may have', () {
      expect(
        planPreview(total: '1080', count: '$maxRates', start: start),
        isNotNull,
      );
      expect(
        planPreview(total: '1080', count: '${maxRates + 1}', start: start),
        isNull,
      );
      // a typed 99999999999 must not reach the calendar
      expect(
        planPreview(total: '1080', count: '99999999999', start: start),
        isNull,
      );
    });

    test('one rate is the whole total, due on the first day', () {
      final p = planPreview(total: '300', count: '1', start: start)!;
      expect(p.rate, 300);
      expect(p.last, start);
    });
  });
  group('what is wrong with a field', () {
    test('the name must be something', () {
      expect(nameIssue(''), PlanIssue.required);
      expect(nameIssue('  '), PlanIssue.required);
      expect(nameIssue('Divano'), isNull);
    });

    test('the total: a number above zero', () {
      expect(totalIssue(''), PlanIssue.invalid);
      expect(totalIssue('abc'), PlanIssue.invalid);
      expect(totalIssue('0'), PlanIssue.notPositive);
      expect(totalIssue('-5'), PlanIssue.notPositive);
      expect(totalIssue('2.299,20'), isNull);
    });

    test('the rates: a whole number from 1 to the most there may be', () {
      expect(countIssue(''), PlanIssue.invalid);
      expect(countIssue('1.5'), PlanIssue.invalid);
      expect(countIssue('0'), PlanIssue.tooFew);
      expect(countIssue('1'), isNull);
      expect(countIssue('$maxRates'), isNull);
      expect(countIssue('${maxRates + 1}'), PlanIssue.tooMany);
    });
  });

  group('ratesSummary', () {
    Installment plan(String id, double total, int count, DateTime first) =>
        Installment(
          id: id,
          userId: 'u',
          description: id,
          totalAmount: total,
          installmentCount: count,
          startDate: first,
        );
    final now = DateTime(2026, 12, 14);

    test(
      'what is owed and what a month costs are the running plans\' only',
      () {
        final macbook = plan('macbook', 2299.2, 24, DateTime(2026, 6, 11));
        final divano = plan('divano', 1080, 12, DateTime(2026, 3, 15));
        final lavatrice = plan('lavatrice', 420, 6, DateTime(2026, 1, 15));

        final s = ratesSummary([lavatrice, macbook, divano], now);

        expect(s.active.map((p) => p.id), ['macbook', 'divano']);
        expect(s.settled.map((p) => p.id), ['lavatrice']);
        expect(s.owed, closeTo(1898.6, 1e-9));
        expect(s.monthly, closeTo(185.8, 1e-9));
      },
    );

    test('nothing running: zero, not a missing figure', () {
      final s = ratesSummary(const [], now);
      expect(s.owed, 0);
      expect(s.monthly, 0);
    });
  });
}
