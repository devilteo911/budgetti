import 'package:budgetti/core/budget_rules.dart';
import 'package:budgetti/core/home_rules.dart';
import 'package:budgetti/models/budget.dart';
import 'package:flutter_test/flutter_test.dart';

/// The Budget screen's rules, as pure functions: the percentage (never clamped),
/// what the display says about it, the rows of the tracked categories and what
/// the Limite sheet is asked. Today is Monday 14 December 2026, the day of the
/// board (`KitRate.png`); every figure below is the board's.
void main() {
  final today = DateTime(2026, 12, 14);

  int percent(double spent, double limit, [DateTime? day]) =>
      budgetPercent(budgetPace(spent, limit, day ?? today));

  group('the percentage, never clamped', () {
    test('0%: nothing spent', () => expect(percent(0, 3800), 0));

    test('99%', () => expect(percent(3762, 3800), 99));

    test('100%: on the limit to the cent, not over it', () {
      expect(percent(3800, 3800), 100);
      expect(budgetPace(3800, 3800, today).over, isFalse);
    });

    test('130% reads 130, not 100', () {
      expect(percent(4940, 3800), 130);
      expect(budgetPace(4940, 3800, today).over, isTrue);
    });

    test('no limit: nothing to measure', () => expect(percent(120, 0), 0));

    test('the figure never says 100 on one side of the lamp only', () {
      // over by a cent or by a third of a percent: 101, not 100
      expect(percent(3800.01, 3800), 101);
      expect(percent(3812, 3800), 101);
      // half a percent over, in float: 100.49999999999999 must not read 100
      expect(percent(100.5, 100), 101);
      // under the limit by a cent, or by a third of a percent: 99, not 100
      expect(percent(3799.99, 3800), 99);
      expect(percent(3788, 3800), 99);
    });

    test('the board: 68% in the light, 104% when it overflows', () {
      expect(percent(2584, 3800), 68);
      expect(percent(3952, 3800), 104);
    });

    test('the board rows round to the nearest whole percent', () {
      for (final (spent, limit, pct) in [
        (312.0, 250.0, 125), // 124.8
        (80.0, 100.0, 80),
        (118.0, 150.0, 79), // 78.67
        (212.0, 300.0, 71), // 70.67
        (412.0, 250.0, 165), // 164.8
        (640.0, 500.0, 128),
        (182.0, 150.0, 121), // 121.33
        (690.0, 700.0, 99), // 98.57
        (140.0, 150.0, 93), // 93.33
      ]) {
        expect(percent(spent, limit), pct, reason: '$spent of $limit');
      }
    });
  });

  group('the display reads the very figures of the Home', () {
    test('2.584 of 3.800: 1.216 free, 868 beyond the pace, lamp out', () {
      final r = budgetReading(2584, 3800, today);
      expect(r.set, isTrue);
      expect(r.percent, 68);
      expect(r.over, isFalse);
      expect(r.lit, isFalse);
      expect(r.amount, 1216);
      expect(r.note, BudgetNote.ahead);
      expect(r.aheadEuros, 868);
      expect(r.daysLeft, 17);
    });

    test('3.952 of 3.800: 152 over with 17 days to go, the lamp is lit', () {
      final r = budgetReading(3952, 3800, today);
      expect(r.percent, 104);
      expect(r.over, isTrue);
      expect(r.lit, isTrue);
      expect(r.amount, 152, reason: 'what is beyond the budget, positive');
      expect(r.note, BudgetNote.overDaysLeft);
      expect(r.daysLeft, 17);
    });

    test('over on the last day of the month: no days ahead to count', () {
      final r = budgetReading(3952, 3800, DateTime(2026, 12, 31));
      expect(r.over, isTrue);
      expect(r.daysLeft, 0);
      expect(r.note, BudgetNote.overLastDay);
    });

    test('over with one day left says so (the copy has a singular)', () {
      final r = budgetReading(3952, 3800, DateTime(2026, 12, 30));
      expect(r.daysLeft, 1);
      expect(r.note, BudgetNote.overDaysLeft);
    });

    test('the calm day: 412 of 3.800 on 8 January is under the pace', () {
      final r = budgetReading(412, 3800, DateTime(2027, 1, 8));
      expect(r.amount, 3388);
      expect(r.note, BudgetNote.under);
      expect(r.daysLeft, 23);
    });

    test('a pace less than half a euro ahead reads as under it', () {
      // 3800 × 14 / 31 = 1716.13
      expect(budgetReading(1716.4, 3800, today).note, BudgetNote.under);
    });

    test('no limit: the display has nothing to say', () {
      final r = budgetReading(120, 0, today);
      expect(r.set, isFalse);
      expect(r.lit, isFalse);
      expect(r.note, BudgetNote.none);
    });

    test('exactly on the limit, a float sum of cents does not light it', () {
      final r = budgetReading(0.1 + 0.2, 0.3, today);
      expect(r.over, isFalse);
      expect(r.lit, isFalse);
      expect(budgetReading(3800.01, 3800, today).lit, isTrue);
      expect(r.percent, 100);
    });

    test('the lamp is the Home\'s lamp, for every figure', () {
      for (final spent in <double>[
        0,
        1716.13,
        3799.99,
        3800,
        3800.01,
        3952,
        9000,
      ]) {
        expect(
          budgetReading(spent, 3800, today).lit,
          lampLit(
            LampSection.budget,
            LampFacts(budgetSpent: spent, budgetLimit: 3800),
            today,
          ),
          reason: '$spent of 3800',
        );
      }
    });

    test(
      'the totals are the sum of the limits and of what is spent on them',
      () {
        final totals = budgetTotals(
          [
            Budget(id: 'a', userId: 'u', category: 'Ristoranti', limit: 250),
            Budget(id: 'b', userId: 'u', category: 'Auto', limit: 500),
          ],
          {'Ristoranti': 312, 'Auto': 100, 'Cibo': 999},
        );
        expect(totals.limit, 750);
        expect(
          totals.spent,
          412,
          reason: 'spending without a limit is not in it',
        );
      },
    );
  });

  group('the tracked rows', () {
    // the board's "Quando si sfora"
    const limits = {
      'Ristoranti': 250.0,
      'Auto': 500.0,
      'Salute': 150.0,
      'Alimentari': 700.0,
      'Vestiti': 150.0,
    };
    const spending = {
      'Ristoranti': 412.0,
      'Auto': 640.0,
      'Salute': 182.0,
      'Alimentari': 690.0,
      'Vestiti': 140.0,
    };
    const names = ['Vestiti', 'Alimentari', 'Salute', 'Auto', 'Ristoranti'];

    List<BudgetLine> lines({
      Iterable<String> categories = names,
      Map<String, double> lim = limits,
      Map<String, double> spent = spending,
      BudgetOrder order = BudgetOrder.used,
    }) => budgetLines(
      categories: categories,
      limits: lim,
      spending: spent,
      today: today,
      order: order,
    );

    test('most used first: the over ones on top, then 99 and 93', () {
      final rows = lines();
      expect(
        [for (final r in rows) r.category],
        ['Ristoranti', 'Auto', 'Salute', 'Alimentari', 'Vestiti'],
      );
      expect([for (final r in rows) r.percent], [165, 128, 121, 99, 93]);
      expect([for (final r in rows) r.over], [true, true, true, false, false]);
    });

    test('the bar stops at the end of its track, the percentage does not', () {
      final rows = lines();
      expect(rows.first.percent, 165);
      expect(rows.first.fill, 1);
      expect(rows.last.fill, closeTo(140 / 150, 1e-9));
    });

    test('the light board: 125, 80, 79, 71', () {
      final rows = lines(
        categories: ['Bollette', 'Altro', 'Salute', 'Ristoranti'],
        lim: {'Ristoranti': 250, 'Altro': 100, 'Salute': 150, 'Bollette': 300},
        spent: {'Ristoranti': 312, 'Altro': 80, 'Salute': 118, 'Bollette': 212},
      );
      expect(
        [for (final r in rows) r.category],
        ['Ristoranti', 'Altro', 'Salute', 'Bollette'],
      );
      expect([for (final r in rows) r.percent], [125, 80, 79, 71]);
    });

    test('a tie is broken by name, whatever order the categories came in', () {
      Iterable<String> order(List<String> cats) => [
        for (final r in lines(
          categories: cats,
          lim: {'b': 100, 'a': 100, 'c': 100},
          spent: {'b': 50, 'a': 50, 'c': 80},
        ))
          r.category,
      ];
      expect(order(['b', 'a', 'c']), ['c', 'a', 'b']);
      expect(order(['c', 'b', 'a']), ['c', 'a', 'b']);
    });

    test('by name: alphabetical, case ignored, whatever is spent', () {
      final rows = lines(
        categories: ['salute', 'Auto', 'Vestiti'],
        lim: {'salute': 10, 'Auto': 10, 'Vestiti': 10},
        spent: {'salute': 9, 'Auto': 1, 'Vestiti': 20},
        order: BudgetOrder.name,
      );
      expect([for (final r in rows) r.category], ['Auto', 'salute', 'Vestiti']);
    });

    test('the key toggles between the two orders', () {
      expect(BudgetOrder.used.other, BudgetOrder.name);
      expect(BudgetOrder.name.other, BudgetOrder.used);
    });

    test('only a category of expense with a limit is a row', () {
      final rows = lines(
        categories: ['Ristoranti', 'Auto', 'Svago'],
        lim: {'Ristoranti': 250, 'Auto': 0, 'Stipendio': 900},
        spent: {'Ristoranti': 10, 'Auto': 10, 'Svago': 10, 'Stipendio': 5},
      );
      expect([for (final r in rows) r.category], ['Ristoranti']);
    });

    test('nothing spent yet is 0%, not a row that disappears', () {
      final rows = lines(
        categories: ['Auto'],
        lim: {'Auto': 500},
        spent: const {},
      );
      expect(rows.single.percent, 0);
      expect(rows.single.spent, 0);
    });

    test('a row on its limit to the cent is not over it', () {
      final rows = lines(
        categories: ['Auto'],
        lim: {'Auto': 0.3},
        spent: {'Auto': 0.1 + 0.2},
      );
      expect(rows.single.over, isFalse);
      expect(rows.single.percent, 100);
    });

    test('the categories with no limit, by name, for "add a limit"', () {
      expect(
        untrackedCategories(
          ['Vestiti', 'auto', 'Svago', 'Casa'],
          {'Vestiti': 150, 'Casa': 0},
        ),
        ['auto', 'Casa', 'Svago'],
      );
    });
  });

  group('the Limite sheet', () {
    test('opens on the limit as the keypad would type it', () {
      expect(limitEntryText(250), '250');
      expect(limitEntryText(1234), '1234');
      expect(limitEntryText(250.5), '250.5');
      expect(limitEntryText(250.55), '250.55');
    });

    test('opens empty when the category has no limit', () {
      expect(limitEntryText(0), '');
    });

    test('says what is already spent this month in the category', () {
      expect(spentIn('Ristoranti', {'Ristoranti': 312, 'Auto': 5}), 312);
      expect(spentIn('Svago', {'Ristoranti': 312}), 0);
      expect(spentIn('Auto', {'Auto': 0.1 + 0.2}), 0.3);
    });

    test('refuses an empty or a zero amount, accepts any positive one', () {
      expect(limitIssue(''), LimitIssue.empty);
      for (final zero in ['0', '0.', '0.0', '0.00']) {
        expect(limitIssue(zero), LimitIssue.notPositive, reason: zero);
      }
      expect(limitIssue('250'), isNull);
      expect(limitIssue('0.01'), isNull);
    });
  });
}
