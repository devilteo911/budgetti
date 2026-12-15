import 'package:budgetti/core/finance_math.dart' show StatsPeriod, ownView;
import 'package:budgetti/core/stats_rules.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

/// What Statistiche says about itself, as pure functions: a month day by day,
/// its pace, the Previsto lamp, the category bars, a category over twelve
/// months, a year's flow. Today is Monday 14 December 2026, the day of the
/// board; every expectation is worked out by hand from the rows below, not
/// from the code.
void main() {
  final today = DateTime(2026, 12, 14);
  final dec = DateTime(2026, 12);
  final nov = DateTime(2026, 11);

  Transaction tx(
    double amount,
    DateTime date, {
    String category = 'Casa',
    String? type,
    List<String> tags = const [],
    double othersShare = 0,
    String? reimbursesId,
  }) => Transaction(
    id: '$date$amount$category',
    accountId: 'a',
    amount: amount,
    date: date,
    description: '',
    category: category,
    type: type ?? (amount < 0 ? 'expense' : 'income'),
    tags: tags,
    othersShare: othersShare,
    reimbursesId: reimbursesId,
  );

  // December so far: 2.584 spent by the 14th, 1.870 by the 9th. A salary, a
  // transfer and a November row that must not count.
  final december = [
    tx(-100, DateTime(2026, 12, 1)),
    tx(-20.5, DateTime(2026, 12, 1, 18)),
    tx(-749.5, DateTime(2026, 12, 3)),
    tx(-1000, DateTime(2026, 12, 9)),
    tx(-500, DateTime(2026, 12, 12)),
    tx(-214, DateTime(2026, 12, 14, 20)),
    tx(3214, DateTime(2026, 12, 2)),
    tx(500, DateTime(2026, 12, 2), type: 'transfer'),
    tx(-999, DateTime(2026, 11, 30)),
  ];
  // November, to the day: 2.105 by the 9th, 2.936 by the 14th, 3.720 in all.
  final november = [
    tx(-300, DateTime(2026, 11, 1)),
    tx(-1805, DateTime(2026, 11, 9)),
    tx(-831, DateTime(2026, 11, 14)),
    tx(-784, DateTime(2026, 11, 30, 23)),
  ];

  group('a month, day by day', () {
    test(
      'expenses: what each day spent, transfers and other months left out',
      () {
        final d = dailyAmounts(december, dec, StatsFlow.expenses);

        expect(d, hasLength(31));
        expect(d[0], 120.5, reason: 'two rows on the 1st');
        expect(
          d[1],
          0,
          reason: 'the 2nd had a salary and a transfer, no spend',
        );
        expect(d[2], 749.5);
        expect(d[8], 1000);
        expect(d[11], 500);
        expect(d[13], 214, reason: 'a row late in the day is still that day');
        expect(d.sublist(14).every((v) => v == 0), isTrue);
      },
    );

    test('income: the salary only; net: what is left of the day', () {
      final inc = dailyAmounts(december, dec, StatsFlow.income);
      final net = dailyAmounts(december, dec, StatsFlow.net);

      expect(inc[1], 3214);
      expect(inc.fold<double>(0, (s, v) => s + v), 3214);
      expect(net[0], -120.5);
      expect(net[1], 3214, reason: 'the transfer is neither');
      expect(net[8], -1000);
    });

    test(
      'the running total reaches 2.584 on the 14th and 1.870 on the 9th',
      () {
        final run = runningTotal(
          dailyAmounts(december, dec, StatsFlow.expenses),
        );

        expect(run[8], 1870);
        expect(run[13], 2584);
        expect(run[30], 2584, reason: 'flat after today');
      },
    );

    test(
      'a shared expense counts the owner\'s part (ownView once, by the caller)',
      () {
        final rows = ownView([
          tx(-172, DateTime(2026, 12, 13), othersShare: 86),
          tx(86, DateTime(2026, 12, 14), reimbursesId: 'x'),
        ]);

        expect(dailyAmounts(rows, dec, StatsFlow.expenses)[12], 86);
        expect(
          dailyAmounts(rows, dec, StatsFlow.income).every((v) => v == 0),
          isTrue,
          reason: 'a reimbursement is not income',
        );
      },
    );

    test(
      'the reading stands on today in this month, on the last day of a past one',
      () {
        expect(readingDay(dec, today), 14);
        expect(readingDay(nov, today), 30);
        expect(
          readingDay(DateTime(2028, 2), today),
          29,
          reason: 'leap February',
        );
        expect(readingDay(DateTime(2025, 12), today), 31, reason: 'a year ago');
      },
    );

    test(
      'days left: 17 on the 14th of 31, none on the last day or in a past month',
      () {
        expect(daysLeft(dec, today), 17);
        expect(daysLeft(dec, DateTime(2026, 12, 31)), 0);
        expect(daysLeft(nov, today), 0);
      },
    );
  });

  group('pace', () {
    test(
      'Previsto: the days left go like the days gone (2.584 by the 14th of 31)',
      () {
        expect(projectedTotal(2584, 14, 31), closeTo(5721.714, 0.001));
        expect(projectedTotal(0, 5, 30), 0);
      },
    );

    test('Previsto is unknown before the month has a day', () {
      expect(projectedTotal(0, 0, 31), isNull);
    });

    test('Al giorno: 2.584 over 14 days', () {
      expect(perDay(2584, 14), closeTo(184.571, 0.001));
      expect(perDay(100, 0), 0);
    });

    test('the previous month on the same date, kept to its own length', () {
      final prev = runningTotal(
        dailyAmounts(november, nov, StatsFlow.expenses),
      );

      expect(previousAt(prev, 9), 2105);
      expect(previousAt(prev, 14), 2936);
      expect(
        previousAt(prev, 31),
        3720,
        reason: 'November has no 31st: its last',
      );
      expect(previousAt(const [], 5), 0);
    });

    test('Su novembre: −12% on the 14th, −11% on the 9th', () {
      expect(changeVs(2584, 2936), closeTo(-11.99, 0.01));
      expect(changeVs(1870, 2105), closeTo(-11.16, 0.01));
    });

    test(
      'no percent against a month that had nothing; a net against a loss reads up',
      () {
        expect(changeVs(500, 0), isNull);
        expect(changeVs(-100, -200), 50, reason: 'less of a loss is +50%');
      },
    );
  });

  group('the Previsto lamp', () {
    bool lamp(StatsFlow f, double? projected, double budget) =>
        projectedOverBudget(flow: f, projected: projected, budget: budget);

    test(
      'lit when the pace takes spending past the budget (5.722 over 3.800)',
      () {
        expect(lamp(StatsFlow.expenses, 5721.71, 3800), isTrue);
      },
    );

    test('not lit under it, nor exactly on it', () {
      expect(lamp(StatsFlow.expenses, 3400, 3800), isFalse);
      expect(lamp(StatsFlow.expenses, 3800, 3800), isFalse);
    });

    test('no budget, no lamp; no projection, no lamp', () {
      expect(lamp(StatsFlow.expenses, 5721.71, 0), isFalse);
      expect(lamp(StatsFlow.expenses, null, 3800), isFalse);
    });

    test(
      'a month read as income or as a net never lights it, whatever the figures',
      () {
        expect(lamp(StatsFlow.income, 9000, 3800), isFalse);
        expect(lamp(StatsFlow.net, 9000, 3800), isFalse);
        expect(
          lamp(StatsFlow.net, -630, 3800),
          isFalse,
          reason: 'a loss reads plainly',
        );
      },
    );
  });

  group('the budget line', () {
    test('under: 1.216 left of 3.800 after 2.584', () {
      final b = budgetLine(2584, 3800);
      expect(b.state, BudgetState.under);
      expect(b.amount, 1216);
    });

    test('over: Ristoranti 312 against 250 is 62 over', () {
      final b = budgetLine(312, 250);
      expect(b.state, BudgetState.over);
      expect(b.amount, 62);
    });

    test('on the limit is under it, with nothing left', () {
      final b = budgetLine(250, 250);
      expect(b.state, BudgetState.under);
      expect(b.amount, 0);
    });

    test(
      'a float sum of cents does not tip it over (0,1 + 0,2 against 0,3)',
      () {
        expect(budgetLine(0.1 + 0.2, 0.3).state, BudgetState.under);
      },
    );

    test('no budget set: nothing to say', () {
      expect(budgetLine(500, 0).state, BudgetState.none);
    });
  });

  group('where the money went', () {
    final totals = {'Ristoranti': 312.0, 'Casa': 850.0, 'Alimentari': 486.0};
    final budgets = {'Casa': 900.0, 'Alimentari': 500.0, 'Ristoranti': 250.0};

    test('largest first, each with its share of the total spent (2.584)', () {
      final rows = breakdown(totals, 2584, budgets: budgets);

      expect(
        [for (final r in rows) r.name],
        ['Casa', 'Alimentari', 'Ristoranti'],
      );
      expect([for (final r in rows) r.percent], [33, 19, 12]);
      expect([for (final r in rows) r.amount], [850, 486, 312]);
    });

    test('the bars share one scale: the biggest of spent and budget (900)', () {
      final r = {
        for (final r in breakdown(totals, 2584, budgets: budgets)) r.name: r,
      };

      expect(r['Casa']!.fill, closeTo(850 / 900, 1e-9));
      expect(r['Casa']!.tick, 1.0, reason: 'the budget is the whole track');
      expect(r['Casa']!.over, 0);
      expect(r['Alimentari']!.fill, closeTo(486 / 900, 1e-9));
      expect(r['Alimentari']!.tick, closeTo(500 / 900, 1e-9));
    });

    test(
      'past its budget the bar is dark up to the tick and orange beyond it',
      () {
        final r = breakdown(totals, 2584, budgets: budgets).last;

        expect(r.name, 'Ristoranti');
        expect(
          r.fill,
          closeTo(250 / 900, 1e-9),
          reason: 'dark stops at the budget',
        );
        expect(r.tick, closeTo(250 / 900, 1e-9));
        expect(
          r.over,
          closeTo(62 / 900, 1e-9),
          reason: 'the orange is the part beyond',
        );
      },
    );

    test('no budget: a plain bar to its amount, no tick, nothing orange', () {
      final rows = breakdown({'Amici': 298.0, 'Famiglia': 240.0}, 2584);

      expect(rows.first.fill, 1.0);
      expect(rows.first.tick, isNull);
      expect(rows.last.fill, closeTo(240 / 298, 1e-9));
      expect(rows.last.over, 0);
    });

    test('equal amounts keep a stable order, by name', () {
      final rows = breakdown({'B': 10.0, 'A': 10.0}, 20);
      expect([for (final r in rows) r.name], ['A', 'B']);
    });

    test('nothing spent: no rows to divide by zero', () {
      expect(breakdown(const {}, 0), isEmpty);
      expect(breakdown({'A': 0.0}, 0).single.percent, 0);
    });

    test(
      'tags do not make a hundred: a spend with two tags counts for both, one with none for neither',
      () {
        final rows = [
          tx(-100, DateTime(2026, 12, 2), tags: ['Amici']),
          tx(-50, DateTime(2026, 12, 3), tags: ['Amici', 'Vacanza']),
          tx(-40, DateTime(2026, 12, 4)),
          tx(-10, DateTime(2026, 12, 5)),
          tx(-30, DateTime(2026, 11, 5)),
          tx(500, DateTime(2026, 12, 6), tags: ['Lavoro']),
        ];

        expect(
          untaggedSpend(rows, StatsPeriod(year: 2026, month: 12)),
          50,
          reason: '40 + 10; the income and November are not December spend',
        );
        // 150 and 50 of a 200 total: 75% and 25%; the 50 € row is in both tags
        final tags = breakdown({'Amici': 150.0, 'Vacanza': 50.0}, 200);
        expect([for (final r in tags) r.percent], [75, 25]);
      },
    );
  });

  group('a category over twelve months', () {
    test(
      'twelve months oldest first, ending at the one asked, zero where it spent nothing',
      () {
        final rows = [
          tx(-30, DateTime(2026, 12, 2), category: 'Ristoranti'),
          tx(-12, DateTime(2026, 12, 20), category: 'Ristoranti'),
          tx(-50, DateTime(2026, 7, 9), category: 'Ristoranti'),
          tx(-999, DateTime(2026, 12, 9), category: 'Casa'),
          tx(-80, DateTime(2025, 12, 9), category: 'Ristoranti'),
          tx(20, DateTime(2026, 12, 9), category: 'Ristoranti'),
        ];

        final t = trendOf(rows, 'Ristoranti', dec);

        expect(t, hasLength(12));
        expect(t.first.month, DateTime(2026, 1));
        expect(t.last.month, dec);
        expect(t.last.amount, 42);
        expect(t[6].amount, 50, reason: 'July');
        expect(t[1].amount, 0);
        // December 2025 is outside the twelve: Jan 2026 … Dec 2026
        expect(t.fold<double>(0, (s, e) => s + e.amount), 92);
      },
    );

    test(
      'the twelve cross a year: ending in February takes March of the year before',
      () {
        final t = trendOf(
          [tx(-40, DateTime(2025, 3, 9), category: 'Auto')],
          'Auto',
          DateTime(2026, 2),
        );

        expect(t.first.month, DateTime(2025, 3));
        expect(t.first.amount, 40);
        expect(t.last.month, DateTime(2026, 2));
      },
    );

    test(
      'the average is the mean of the twelve bars: 3.216 over 12 is 268',
      () {
        expect(mean([for (var i = 0; i < 12; i++) i < 6 ? 300.0 : 236.0]), 268);
        expect(mean(const []), 0);
      },
    );

    test('a category\'s share of the month, rounded: 312 of 2.584 is 12%', () {
      expect(percentOf(312, 2584), 12);
      expect(percentOf(0, 0), 0);
    });
  });

  group('a year', () {
    // One income and one expense a month, the board's year: Jan to Dec.
    const income = [
      4200,
      3900,
      5100,
      4300,
      4800,
      6200,
      4500,
      2900,
      4700,
      5200,
      4600,
      3214,
    ];
    const spent = [
      3100,
      3350,
      3600,
      3900,
      3450,
      4100,
      4650,
      3800,
      3300,
      3480,
      3720,
      2584,
    ];
    final rows = [
      for (var m = 0; m < 12; m++) ...[
        tx(income[m].toDouble(), DateTime(2026, m + 1, 5)),
        tx(-spent[m].toDouble(), DateTime(2026, m + 1, 6)),
      ],
    ];

    test(
      'a flow a month up to the current one, with what came in and went out',
      () {
        final f = yearFlows(rows, 2026, today);

        expect(f, hasLength(12));
        expect(f.first.month, DateTime(2026, 1));
        expect(f.last.income, 3214);
        expect(f.last.expense, 2584);
        expect(f.last.net, 630);
      },
    );

    test('mid-year it stops at the current month; a past year has twelve', () {
      expect(yearFlows(rows, 2026, DateTime(2026, 6, 10)), hasLength(6));
      expect(yearFlows(rows, 2026, DateTime(2027, 2, 1)), hasLength(12));
    });

    test('the year: 53.614 in, 43.034 out, +10.580, 20% put aside', () {
      final f = yearFlows(rows, 2026, today);
      final t = yearTotals(f);

      expect(t.income, 53614);
      expect(t.expense, 43034);
      expect(t.net, 10580);
      expect(savedPercent(t.income, t.net), 20);
    });

    test(
      'nothing saved is not a percentage of nothing; a loss is a negative one',
      () {
        expect(savedPercent(0, 0), isNull);
        expect(savedPercent(1000, -250), -25);
      },
    );

    test('July and August closed at a loss; the open month never is', () {
      final f = yearFlows(rows, 2026, today);
      expect(lossMonths(f, today), [7, 8]);

      // December on the 14th has spent more than it has earned: still open
      final open = yearFlows(
        [tx(100, DateTime(2026, 12, 2)), tx(-300, DateTime(2026, 12, 3))],
        2026,
        today,
      );
      expect(open.last.net, -200);
      expect(lossMonths(open, today), isEmpty);
      // closed, the same month is a loss
      expect(lossMonths(open, DateTime(2027, 1, 3)), [12]);
    });

    test('the average row: 4.468 in, 3.586 out, 882 net a month', () {
      final a = monthlyAverage(yearFlows(rows, 2026, today));

      expect(a.income, closeTo(4467.83, 0.01));
      expect(a.expense, closeTo(3586.17, 0.01));
      expect(a.net, closeTo(881.67, 0.01));
    });

    test('a ledger that starts in June has no January to average', () {
      final a = monthlyAverage([
        for (var m = 1; m <= 5; m++) MonthFlow(DateTime(2026, m), 0, 0),
        MonthFlow(DateTime(2026, 6), 3000, 1000),
        MonthFlow(DateTime(2026, 7), 2000, 3000),
        MonthFlow(DateTime(2026, 8), 0, 0),
      ]);

      // three months from June: 5.000 in, 4.000 out; an empty month after the
      // first one is a month with nothing in it and counts
      expect(a.income, closeTo(5000 / 3, 0.001));
      expect(a.expense, closeTo(4000 / 3, 0.001));
      expect(a.net, closeTo(1000 / 3, 0.001));
    });

    test('a year with no rows has months of zero and no average to divide', () {
      final f = yearFlows(const [], 2025, today);
      expect(f.every((m) => m.income == 0 && m.expense == 0), isTrue);
      expect(monthlyAverage(const []).net, 0);
    });
  });

  group('the year ruler', () {
    final now = DateTime(2026, 12, 14);

    test('five years ending at the current one', () {
      expect(rulerYears(2026, now), [2022, 2023, 2024, 2025, 2026]);
      expect(rulerYears(2024, now), [2022, 2023, 2024, 2025, 2026]);
    });

    test(
      'further back the chosen year keeps itself two from the right edge',
      () {
        expect(rulerYears(2022, now), [2020, 2021, 2022, 2023, 2024]);
      },
    );

    test('a step never goes past the current year', () {
      expect(stepYear(2026, 1, now), 2026);
      expect(stepYear(2026, -1, now), 2025);
      expect(stepYear(2023, 2, now), 2025);
    });
  });

  group('what to read for a period', () {
    test(
      'a month: from the 1st of the month before to the end of it, over a year end too',
      () {
        final w = statsWindow(StatsPeriod(year: 2026, month: 12));
        expect(w.start, DateTime(2026, 11, 1));
        expect(w.end, DateTime(2026, 12, 31, 23, 59, 59, 999));

        expect(
          statsWindow(StatsPeriod(year: 2026, month: 1)).start,
          DateTime(2025, 12, 1),
        );
      },
    );

    test('a year: January to the last millisecond of December', () {
      final w = statsWindow(StatsPeriod(year: 2025));
      expect(w.start, DateTime(2025));
      expect(w.end, DateTime(2025, 12, 31, 23, 59, 59, 999));
    });

    test(
      'a category over twelve months reaches eleven months before the month',
      () {
        final w = categoryWindow(StatsPeriod(year: 2026, month: 12), today);
        expect(w.start, DateTime(2026, 1));
        expect(w.end, DateTime(2026, 12, 31, 23, 59, 59, 999));

        expect(
          categoryWindow(StatsPeriod(year: 2026, month: 2), today).start,
          DateTime(2025, 3),
        );
      },
    );

    test(
      'a category over a year ends at the current month while it runs, at December once over',
      () {
        final run = categoryWindow(StatsPeriod(year: 2026), today);
        expect(run.start, DateTime(2026, 1));
        expect(run.end, DateTime(2026, 12, 31, 23, 59, 59, 999));
        expect(
          trendEnd(StatsPeriod(year: 2026), DateTime(2026, 6, 10)),
          DateTime(2026, 6),
        );
        expect(trendEnd(StatsPeriod(year: 2025), today), DateTime(2025, 12));
      },
    );
  });
}
