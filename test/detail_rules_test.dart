import 'package:budgetti/core/detail_rules.dart';
import 'package:budgetti/core/finance_math.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

/// What the transaction's detail screen works out before it draws: the three
/// parts of a shared expense, the incomes offered for a reimbursement, the ticks
/// of a plan and the knob's guess of how a share was split. The figures are the
/// Dettaglio board's.
void main() {
  Transaction expense(double amount, double share, {String id = 'e'}) =>
      Transaction(
        id: id,
        accountId: 'w1',
        amount: -amount,
        date: DateTime(2026, 12, 6),
        description: 'Biglietti concerto',
        category: 'Svago',
        othersShare: share,
      );

  Transaction income(
    String id,
    double amount,
    DateTime date, {
    String? reimburses,
    String type = 'income',
  }) => Transaction(
    id: id,
    accountId: 'w1',
    amount: amount,
    date: date,
    description: id,
    category: 'Rimborsi',
    type: type,
    reimbursesId: reimburses,
  );

  group('the three parts of a shared expense', () {
    test('215 euros, 129 owed, 86 back: 86 yours, 86 back, 43 missing', () {
      final e = expense(215, 129);
      final r = receivable(e, [
        e,
        income('luca', 43, DateTime(2026, 12, 12), reimburses: 'e'),
        income('sara', 43, DateTime(2026, 12, 13), reimburses: 'e'),
      ]);

      final p = shareParts(e, r);

      expect(p.own, 86);
      expect(p.received, 86);
      expect(p.missing, 43);
      expect(p.surplus, 0);
    });

    test('nothing back yet: the whole share is missing', () {
      final e = expense(215, 129);

      final p = shareParts(e, receivable(e, [e]));

      expect((p.own, p.received, p.missing), (86.0, 0.0, 129.0));
    });

    test(
      'more came back than was owed: the bar is full, the rest is a surplus',
      () {
        final e = expense(100, 40);
        final r = receivable(e, [
          e,
          income('a', 47, DateTime(2026, 12, 8), reimburses: 'e'),
        ]);

        final p = shareParts(e, r);

        expect(
          (p.own, p.received, p.missing, p.surplus),
          (60.0, 40.0, 0.0, 7.0),
        );
      },
    );

    test('an expense of which nothing is shared is all yours', () {
      final e = expense(60, 0);

      final p = shareParts(e, receivable(e, [e]));

      expect((p.own, p.received, p.missing), (60.0, 0.0, 0.0));
    });
  });

  group('the incomes offered for a reimbursement', () {
    final marco = income('marco', 43, DateTime(2026, 12, 15));
    final anna = income('anna', 20, DateTime(2026, 12, 12));
    final fattura = income('fattura', 1830, DateTime(2026, 12, 11));
    final trasferta = income('trasferta', 112.4, DateTime(2026, 12, 9));

    test('free incomes only, the most recent first', () {
      final linked = income(
        'luca',
        43,
        DateTime(2026, 12, 14),
        reimburses: 'e',
      );
      final spent = expense(30, 0, id: 'x');
      final transfer = income(
        'giro',
        500,
        DateTime(2026, 12, 14),
        type: 'transfer',
      );

      final c = reimbursementCandidates([
        trasferta,
        linked,
        anna,
        spent,
        transfer,
        marco,
        fattura,
      ], outstanding: 43);

      expect(c.rows.map((t) => t.id), [
        'marco',
        'anna',
        'fattura',
        'trasferta',
      ]);
    });

    test('the first with the right amount is already chosen', () {
      final c = reimbursementCandidates([
        anna,
        marco,
        fattura,
        income('luca2', 43, DateTime(2026, 12, 1)),
      ], outstanding: 43);

      expect(c.preselected, 'marco');
    });

    test('nothing matches the amount: nothing is chosen for the owner', () {
      final c = reimbursementCandidates([anna, fattura], outstanding: 43);

      expect(c.preselected, isNull);
    });

    test('the amount is compared to the cent, not as a float', () {
      final c = reimbursementCandidates([
        income('a', 0.1 + 0.2, DateTime(2026, 12, 1)),
      ], outstanding: 0.3);

      expect(c.preselected, 'a');
    });
  });

  group('the ticks of a plan', () {
    test('24 rates, 7 paid by the calendar, 6 linked to a movement', () {
      final ticks = rataTicks(count: 24, paid: 7, linked: 6);

      expect(ticks.where((t) => t == RataTick.linked).length, 6);
      expect(ticks.where((t) => t == RataTick.unlinked).length, 1);
      expect(ticks.where((t) => t == RataTick.future).length, 17);
      expect(ticks.length, 24);
      expect(
        ticks.first,
        RataTick.linked,
        reason: 'the linked ones come first',
      );
    });

    test(
      'more linked than the calendar says: they are all drawn, none hollow',
      () {
        final ticks = rataTicks(count: 24, paid: 7, linked: 9);

        expect(ticks.where((t) => t == RataTick.linked).length, 9);
        expect(ticks.where((t) => t == RataTick.unlinked), isEmpty);
        expect(ticks.length, 24);
      },
    );

    test('a plan of nothing has no ticks, and links never pass the count', () {
      expect(rataTicks(count: 0, paid: 0, linked: 0), isEmpty);
      expect(rataTicks(count: 3, paid: 3, linked: 5).length, 3);
    });
  });

  group('how a share was split, for the knob', () {
    test('215 of which 129 owed: five people, one offered', () {
      expect(inferSplit(215, 129), (people: 5, offered: 1, all: false));
    });

    test('nothing shared is one person', () {
      expect(inferSplit(100, 0), (people: 1, offered: 0, all: false));
    });

    test('the whole amount owed is "all advanced"', () {
      expect(inferSplit(80, 80), (people: 1, offered: 0, all: true));
    });

    test('a third owed is three people, one offered', () {
      expect(inferSplit(100, 33.33), (people: 3, offered: 1, all: false));
    });

    test('a share typed by hand matches no split: no guess', () {
      expect(inferSplit(100, 12.3), isNull);
    });
  });

  group('giving up the rest', () {
    test('86 yours becomes 129: the 43 that will not come back are yours', () {
      final e = expense(215, 129);
      final rows = [
        e,
        income('luca', 43, DateTime(2026, 12, 12), reimburses: 'e'),
        income('sara', 43, DateTime(2026, 12, 13), reimburses: 'e'),
      ];

      final g = giveUpPreview(e, rows);

      expect(g.yours, 86);
      expect(g.becomes, 129);
      expect(g.givenUp, 43);
    });
  });
}
