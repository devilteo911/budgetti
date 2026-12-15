import 'package:budgetti/core/home_rules.dart';
import 'package:budgetti/models/installment.dart';
import 'package:budgetti/models/piva.dart';
import 'package:flutter_test/flutter_test.dart';

/// The Home's rules, as pure functions: when a lamp is lit, what "In arrivo"
/// lists, what the Partita IVA key says, and how far ahead of its pace a budget
/// is. Today is Monday 14 December 2026, the day of the board.
void main() {
  final today = DateTime(2026, 12, 14);

  PivaDeadline deadline(
    String label,
    DateTime? due, {
    double amount = 100,
    bool estimated = false,
    DateTime? paid,
  }) => PivaDeadline(
    key: '2026:$label',
    kind: 'contributi',
    label: label,
    dueDate: due,
    amount: amount,
    estimated: estimated,
    paidDate: paid,
    paymentId: null,
    note: '',
  );

  Installment plan(
    String name, {
    required DateTime first,
    int rates = 12,
    double total = 1200,
  }) => Installment(
    id: name,
    userId: 'u',
    description: name,
    totalAmount: total,
    installmentCount: rates,
    startDate: first,
  );

  bool lit(LampSection s, LampFacts f) => lampLit(s, f, today);

  group('the lamp', () {
    test('drafts to review light the Da rivedere key; none, no lamp', () {
      expect(lit(LampSection.review, const LampFacts(drafts: 3)), isTrue);
      expect(lit(LampSection.review, const LampFacts()), isFalse);
    });

    test(
      'an official Partita IVA deadline within 7 days lights it, 8 does not',
      () {
        bool piva(DateTime due) => lit(
          LampSection.piva,
          LampFacts(deadlines: [deadline('saldo', due)]),
        );
        expect(piva(DateTime(2026, 12, 16)), isTrue);
        expect(piva(DateTime(2026, 12, 14)), isTrue, reason: 'due today');
        expect(piva(DateTime(2026, 12, 21)), isTrue, reason: 'day 7');
        expect(piva(DateTime(2026, 12, 22)), isFalse, reason: 'day 8');
      },
    );

    test('an official deadline past its day, unpaid, lights it', () {
      final f = LampFacts(
        deadlines: [deadline('saldo', DateTime(2026, 12, 1))],
      );
      expect(lit(LampSection.piva, f), isTrue);
    });

    test('an estimated deadline never lights it, near or past', () {
      final near = LampFacts(
        deadlines: [
          deadline('acconto', DateTime(2026, 12, 16), estimated: true),
        ],
      );
      final past = LampFacts(
        deadlines: [
          deadline('acconto', DateTime(2026, 11, 30), estimated: true),
        ],
      );
      expect(lit(LampSection.piva, near), isFalse);
      expect(
        lit(LampSection.piva, past),
        isFalse,
        reason: 'an unrecorded deadline is neutral',
      );
    });

    test('a paid deadline, or one with no day, does not light it', () {
      final paid = LampFacts(
        deadlines: [
          deadline(
            'saldo',
            DateTime(2026, 12, 16),
            paid: DateTime(2026, 12, 10),
          ),
        ],
      );
      final noDay = LampFacts(deadlines: [deadline('saldo', null)]);
      expect(lit(LampSection.piva, paid), isFalse);
      expect(lit(LampSection.piva, noDay), isFalse);
    });

    test(
      'an official deadline of 0 € ("acconto non dovuto") is nothing to pay',
      () {
        final f = LampFacts(
          deadlines: [deadline('acconto', DateTime(2026, 12, 16), amount: 0)],
        );
        expect(lit(LampSection.piva, f), isFalse);
      },
    );

    test('one official deadline among others is enough', () {
      final f = LampFacts(
        deadlines: [
          deadline('a', DateTime(2027, 2, 16)),
          deadline('b', DateTime(2026, 12, 15), estimated: true),
          deadline('c', DateTime(2026, 12, 17)),
        ],
      );
      expect(lit(LampSection.piva, f), isTrue);
    });

    test(
      'a budget over 100% lights it; exactly 100%, no limit, or a float sum, no',
      () {
        bool budget(double spent, double limit) => lit(
          LampSection.budget,
          LampFacts(budgetSpent: spent, budgetLimit: limit),
        );
        expect(budget(3800.01, 3800), isTrue);
        expect(budget(4100, 3800), isTrue);
        expect(budget(3800, 3800), isFalse);
        expect(budget(2584, 3800), isFalse);
        expect(budget(50, 0), isFalse, reason: 'no budget set');
        expect(budget(0.1 + 0.2, 0.3), isFalse, reason: 'cents, not floats');
      },
    );

    test('an error to fix lights Impostazioni', () {
      expect(
        lit(LampSection.settings, const LampFacts(errorToFix: true)),
        isTrue,
      );
      expect(lit(LampSection.settings, const LampFacts()), isFalse);
    });

    test('Rate and Da ricevere are never lit, whatever else is', () {
      final everything = LampFacts(
        drafts: 5,
        deadlines: [deadline('saldo', DateTime(2026, 12, 1))],
        budgetSpent: 9000,
        budgetLimit: 3800,
        errorToFix: true,
      );
      expect(lit(LampSection.rates, everything), isFalse);
      expect(lit(LampSection.toReceive, everything), isFalse);
      // the same facts do light the sections that decide
      for (final s in [
        LampSection.review,
        LampSection.piva,
        LampSection.budget,
        LampSection.settings,
      ]) {
        expect(lit(s, everything), isTrue, reason: '$s');
      }
    });
  });

  // The per-deadline rule the Home key, the Partita IVA display and the rows of
  // "Tutte le scadenze" all read: one function, the four states of the engine.
  group('deadlineLit: one deadline, four states', () {
    bool lit(PivaDeadline d) => deadlineLit(d, today);

    test('paid: never, whatever its day', () {
      final paid = DateTime(2026, 12, 10);
      expect(lit(deadline('a', DateTime(2026, 12, 16), paid: paid)), isFalse);
      expect(lit(deadline('b', DateTime(2026, 12, 1), paid: paid)), isFalse);
    });

    test('due: an official one within 7 days lights it (today and day 7 too)', () {
      expect(lit(deadline('a', DateTime(2026, 12, 16))), isTrue);
      expect(lit(deadline('b', DateTime(2026, 12, 14))), isTrue);
      expect(lit(deadline('c', DateTime(2026, 12, 21))), isTrue);
    });

    test('due: beyond day 7, an estimate, or 0 € does not', () {
      expect(lit(deadline('a', DateTime(2026, 12, 22))), isFalse);
      expect(
        lit(deadline('b', DateTime(2026, 12, 16), estimated: true)),
        isFalse,
      );
      expect(lit(deadline('c', DateTime(2026, 12, 16), amount: 0)), isFalse);
    });

    test('due with no day: nothing to count down to', () {
      expect(lit(deadline('a', null)), isFalse);
    });

    test('overdue: an official one past its day, unpaid, lights it', () {
      expect(lit(deadline('a', DateTime(2026, 12, 1))), isTrue);
      expect(lit(deadline('b', DateTime(2025, 6, 30))), isTrue, reason: 'old');
      expect(
        lit(deadline('c', DateTime(2026, 12, 1), amount: 0)),
        isFalse,
        reason: 'acconto non dovuto',
      );
    });

    test('unrecorded: an estimate past its day is neutral, never lit', () {
      final d = deadline('a', DateTime(2026, 11, 30), estimated: true);
      expect(deadlineState(d, today), DeadlineState.unrecorded);
      expect(lit(d), isFalse);
    });

    test('daysBetween counts calendar days, negative once past', () {
      expect(daysBetween(today, DateTime(2026, 12, 16)), 2);
      expect(daysBetween(today, DateTime(2026, 12, 14, 23)), 0);
      expect(daysBetween(today, DateTime(2026, 12, 1)), -13);
    });
  });

  group('In arrivo', () {
    final divano = plan(
      'Divano',
      first: DateTime(2026, 3, 15),
    ); // rata 10 on 15 Dec
    final macbook = plan(
      'MacBook',
      first: DateTime(2026, 6, 11),
      rates: 24,
      total: 2299.2,
    ); // rata 8 on 11 Jan
    final inps = deadline(
      'Contributi INPS, saldo',
      DateTime(2026, 12, 16),
      amount: 1240,
    );

    test('the busy day of the board: rata, deadline, rata, earliest first', () {
      final rows = upcoming([inps], [macbook, divano], today);
      expect(rows.map((r) => r.title), [
        'Divano',
        'Contributi INPS, saldo',
        'MacBook',
      ]);
      expect(rows.map((r) => r.day), [
        DateTime(2026, 12, 15),
        DateTime(2026, 12, 16),
        DateTime(2027, 1, 11),
      ]);
      expect(rows.map((r) => r.amount.toStringAsFixed(2)), [
        '100.00',
        '1240.00',
        '95.80',
      ]);
      expect(rows.map((r) => r.daysAway), [1, 2, 28]);
    });

    test('at most three rows, the three earliest', () {
      final more = [
        deadline('a', DateTime(2026, 12, 20)),
        deadline('b', DateTime(2026, 12, 18)),
        deadline('c', DateTime(2026, 12, 30)),
      ];
      final rows = upcoming(more, [divano, macbook], today);
      expect(rows.map((r) => r.title), ['Divano', 'b', 'a']);
      expect(upcoming(more, [divano, macbook], today, cap: 5).length, 5);
    });

    test('a plan counts once: its next rata, "rata 10 di 12"', () {
      final rows = upcoming(const [], [divano], today);
      expect(rows, hasLength(1));
      expect(rows.single.kind, UpcomingKind.rate);
      expect(rows.single.rateNumber, 10);
      expect(rows.single.rateTotal, 12);
    });

    test('a settled plan has no next rata', () {
      final done = plan('Vecchio', first: DateTime(2025, 1, 5), rates: 6);
      expect(upcoming(const [], [done], today), isEmpty);
    });

    test(
      'unpaid deadlines only: paid and unrecorded stay out, overdue comes first',
      () {
        final rows = upcoming(
          [
            deadline(
              'paid',
              DateTime(2026, 12, 20),
              paid: DateTime(2026, 12, 1),
            ),
            deadline('unrecorded', DateTime(2026, 11, 30), estimated: true),
            deadline('no day', null),
            deadline('overdue', DateTime(2026, 12, 1)),
            deadline('next', DateTime(2026, 12, 18), estimated: true),
          ],
          const [],
          today,
        );
        expect(rows.map((r) => r.title), ['overdue', 'next']);
        expect(rows.every((r) => r.kind == UpcomingKind.deadline), isTrue);
      },
    );

    test('a deadline of 0 € is not coming', () {
      final rows = upcoming(
        [deadline('non dovuto', DateTime(2026, 12, 16), amount: 0)],
        const [],
        today,
      );
      expect(rows, isEmpty);
    });

    test(
      'a tie keeps the deadlines before the plans, each in the order given',
      () {
        final same = deadline('Scadenza', DateTime(2026, 12, 15));
        final rows = upcoming([same], [divano], today);
        expect(rows.map((r) => r.title), ['Scadenza', 'Divano']);
      },
    );

    test('nothing coming is an empty list', () {
      expect(upcoming(const [], const [], today), isEmpty);
    });
  });

  group('the Partita IVA key says what is next', () {
    PivaKeyState state(List<PivaDeadline> rows) => pivaKeyState(rows, today);

    test('no unpaid deadline: nothing', () {
      expect(state(const []).kind, PivaKeyKind.none);
      expect(
        state([
          deadline('x', DateTime(2026, 12, 20), paid: DateTime(2026, 12, 1)),
        ]).kind,
        PivaKeyKind.none,
      );
    });

    test('within 7 days: in N days, 0 on the day', () {
      final s = state([deadline('x', DateTime(2026, 12, 16))]);
      expect(s.kind, PivaKeyKind.soon);
      expect(s.days, 2);
      expect(state([deadline('x', DateTime(2026, 12, 14))]).days, 0);
    });

    test('further away: the day itself', () {
      final s = state([deadline('x', DateTime(2027, 2, 16))]);
      expect(s.kind, PivaKeyKind.later);
      expect(s.day, DateTime(2027, 2, 16));
    });

    test('the nearest unpaid one wins, estimated or not', () {
      final s = state([
        deadline('far', DateTime(2027, 2, 16)),
        deadline('near', DateTime(2026, 12, 17), estimated: true),
      ]);
      expect(s.kind, PivaKeyKind.soon);
      expect(s.days, 3);
    });

    test('a deadline of 0 € says nothing', () {
      expect(
        state([deadline('non dovuto', DateTime(2026, 12, 16), amount: 0)]).kind,
        PivaKeyKind.none,
      );
    });

    test(
      'an official overdue one says overdue; an unrecorded one is not that',
      () {
        expect(
          state([deadline('x', DateTime(2026, 12, 1))]).kind,
          PivaKeyKind.overdue,
        );
        expect(
          state([deadline('x', DateTime(2026, 12, 1), estimated: true)]).kind,
          PivaKeyKind.none,
        );
      },
    );
  });

  group('the budget against its pace', () {
    test(
      'the busy day: 2.584 of 3.800 on 14 December is 868 over the pace',
      () {
        final p = budgetPace(2584, 3800, today);
        expect(p.pct, closeTo(0.68, 0.0001));
        expect(p.free, 1216);
        expect(p.aheadEuros, 868);
        expect(p.over, isFalse);
      },
    );

    test('the calm day: 412 of 3.800 on 8 January is under the pace', () {
      final p = budgetPace(412, 3800, DateTime(2027, 1, 8));
      expect(p.free, 3388);
      expect(p.aheadEuros, lessThanOrEqualTo(0));
    });

    test('over the limit the percentage is not clamped', () {
      final p = budgetPace(4180, 3800, today);
      expect(p.pct, closeTo(1.1, 0.0001));
      expect(p.free, -380);
      expect(p.over, isTrue);
    });

    test('the pace follows the length of the month', () {
      // half of February (14 of 28 days) is half of the limit
      expect(budgetPace(0, 2800, DateTime(2027, 2, 14)).evenSpend, 1400);
    });

    test('a pace less than half a euro ahead reads as on pace', () {
      // 3800 × 14 / 31 = 1716.13
      expect(budgetPace(1716.4, 3800, today).aheadEuros, 0);
    });

    test(
      'the bar: dark up to the even spend, the rest of what is spent beyond it',
      () {
        final p = budgetPace(2584, 3800, today);
        expect(p.spentFraction, closeTo(0.68, 0.0001));
        expect(p.inPaceFraction, closeTo(1716.13 / 3800, 0.0001));
        final under = budgetPace(412, 3800, DateTime(2027, 1, 8));
        expect(
          under.inPaceFraction,
          under.spentFraction,
          reason: 'nothing beyond the pace',
        );
        expect(
          budgetPace(4180, 3800, today).spentFraction,
          1,
          reason: 'the bar stops at the end',
        );
      },
    );

    test('how near a deadline reads', () {
      expect(deadlineWhen(-1), DeadlineWhen.overdue);
      expect(deadlineWhen(0), DeadlineWhen.soon);
      expect(deadlineWhen(7), DeadlineWhen.soon);
      expect(deadlineWhen(8), DeadlineWhen.later);
    });

    test('no limit: nothing to measure', () {
      final p = budgetPace(100, 0, today);
      expect(p.pct, 0);
      expect(p.over, isFalse);
    });
  });
}
