import 'package:budgetti/core/movimenti_rules.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

/// The day groups of the Movimenti list: what each header says about its day.
void main() {
  Transaction tx(
    String id,
    DateTime date,
    double amount, {
    String type = 'expense',
    double othersShare = 0,
    String? reimbursesId,
  }) => Transaction(
    id: id,
    accountId: 'a',
    amount: amount,
    date: date,
    description: id,
    category: 'x',
    type: amount > 0 && type == 'expense' ? 'income' : type,
    othersShare: othersShare,
    reimbursesId: reimbursesId,
  );

  group('dayGroups', () {
    test(
      'groups the rows by calendar day, newest day first, rows in order',
      () {
        final groups = dayGroups([
          tx('c', DateTime(2026, 12, 14, 18, 5), -54.20),
          tx('b', DateTime(2026, 12, 14, 9), -10),
          tx('a', DateTime(2026, 12, 11, 23, 59), 1734.20),
        ]);

        expect(
          [for (final g in groups) g.day],
          [DateTime(2026, 12, 14), DateTime(2026, 12, 11)],
        );
        expect(
          [
            for (final g in groups) [for (final t in g.rows) t.id],
          ],
          [
            ['c', 'b'],
            ['a'],
          ],
        );
      },
    );

    test('the net of a day is its rows summed, to the cent', () {
      final groups = dayGroups([
        tx('a', DateTime(2026, 12, 13, 12), -60),
        tx('b', DateTime(2026, 12, 13, 8), -129),
        tx('c', DateTime(2026, 12, 11), 1734.20),
        tx('d', DateTime(2026, 12, 11), -0.10),
        tx('e', DateTime(2026, 12, 11), -0.20),
      ]);

      expect(groups[0].net, -189.00);
      expect(groups[1].net, 1733.90);
    });

    // The header adds up the rows under it, as the board does ("Ieri −189,00"
    // over −60 and a −129 dinner of which the owner's part is 86): the own
    // share is the period figure's rule, not the day's.
    test('a shared expense adds up as its row reads, not as its own share', () {
      final groups = dayGroups([
        tx('dinner', DateTime(2026, 12, 13), -129, othersShare: 43),
      ]);

      expect(groups.single.net, -129);
      expect(groups.single.rows.single.amount, -129);
    });

    test('a reimbursement adds up as the row it is', () {
      final groups = dayGroups([
        tx('back', DateTime(2026, 12, 13), 43, reimbursesId: 'dinner'),
        tx('pay', DateTime(2026, 12, 13), 100),
      ]);

      expect(groups.single.net, 143);
      expect(groups.single.rows, hasLength(2));
    });

    test('a transfer is neither income nor expense', () {
      final groups = dayGroups([
        tx('move', DateTime(2026, 12, 13), 500, type: 'transfer'),
        tx('out', DateTime(2026, 12, 13), -30),
      ]);

      expect(groups.single.net, -30);
    });

    test('a day that nets to nothing reads 0, never -0', () {
      final groups = dayGroups([
        tx('a', DateTime(2026, 12, 13), -0.1),
        tx('b', DateTime(2026, 12, 13), -0.2),
        tx('c', DateTime(2026, 12, 13), 0.3),
      ]);

      expect(groups.single.net, 0);
      expect(groups.single.net.isNegative, isFalse);
    });

    test('no rows, no groups', () {
      expect(dayGroups(const []), isEmpty);
    });
  });

  group('monthGroups', () {
    test('groups the rows by month, newest first, rows in order', () {
      final groups = monthGroups([
        tx('c', DateTime(2026, 12, 14), -10),
        tx('b', DateTime(2026, 12, 2), -20),
        tx('a', DateTime(2026, 11, 30, 23, 59), -5),
        tx('z', DateTime(2025, 12, 31), -1),
      ]);

      expect(
        [for (final g in groups) g.day],
        [DateTime(2026, 12), DateTime(2026, 11), DateTime(2025, 12)],
      );
      expect(
        [
          for (final g in groups) [for (final t in g.rows) t.id],
        ],
        [
          ['c', 'b'],
          ['a'],
          ['z'],
        ],
      );
      expect(groups.first.net, -30);
    });
  });

  group('dayKind', () {
    final now = DateTime(2026, 12, 14, 18, 55);

    test('today, yesterday, any other day', () {
      expect(dayKind(DateTime(2026, 12, 14), now), DayKind.today);
      expect(dayKind(DateTime(2026, 12, 13), now), DayKind.yesterday);
      expect(dayKind(DateTime(2026, 12, 11), now), DayKind.other);
      expect(dayKind(DateTime(2026, 12, 15), now), DayKind.other);
    });

    test('yesterday across a month and a year', () {
      expect(
        dayKind(DateTime(2026, 11, 30), DateTime(2026, 12, 1)),
        DayKind.yesterday,
      );
      expect(
        dayKind(DateTime(2025, 12, 31), DateTime(2026, 1, 1, 0, 5)),
        DayKind.yesterday,
      );
    });
  });

  group('deleteSummary', () {
    Transaction named(
      String id,
      String name,
      double amount, {
      String category = 'Casa',
    }) => Transaction(
      id: id,
      accountId: 'a',
      amount: amount,
      date: DateTime(2026, 12, 14),
      description: name,
      category: category,
      type: amount > 0 ? 'income' : 'expense',
    );

    test('names the rows and adds them up as they read', () {
      final s = deleteSummary([
        named('1', 'Esselunga', -54.20),
        named('2', 'Vega Carburanti', -60),
      ]);

      expect(s.shown, ['Esselunga', 'Vega Carburanti']);
      expect(s.more, 0);
      expect(s.total, -114.20);
    });

    test('names three at most and counts the rest', () {
      final s = deleteSummary([
        for (var i = 1; i <= 5; i++) named('$i', 'Voce $i', -1),
      ]);

      expect(s.shown, ['Voce 1', 'Voce 2', 'Voce 3']);
      expect(s.more, 2);
      expect(s.total, -5);
    });

    test('an income and an expense net out, to the cent', () {
      final s = deleteSummary([
        named('1', 'a', -0.1),
        named('2', 'b', -0.2),
        named('3', 'c', 0.3),
      ]);

      expect(s.total, 0);
      expect(s.total.isNegative, isFalse);
    });

    test('a row without a description is named by its category', () {
      final s = deleteSummary([named('1', '  ', -5, category: 'Svago')]);

      expect(s.shown, ['Svago']);
    });
  });
}
