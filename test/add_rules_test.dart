import 'package:budgetti/core/add_rules.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

/// The Aggiungi screen's rules: what the keypad types, what the tile says of a
/// day, and what the display says of a merchant the ledger knows.
void main() {
  setUpAll(() => initializeDateFormatting('it'));

  String typed(Iterable<String> keys) =>
      keys.fold('', (text, key) => pressAmountKey(text, key));

  group('pressAmountKey', () {
    test('digits are appended', () {
      expect(typed(['5', '4']), '54');
    });

    test(
      'a leading zero is replaced by the next digit, and does not repeat',
      () {
        expect(typed(['0', '5']), '5');
        expect(typed(['0', '0', '0']), '0');
      },
    );

    test(
      'the decimal point opens a zero on an empty amount, and comes once',
      () {
        expect(typed(['.']), '0.');
        expect(typed(['5', '4', '.']), '54.');
        expect(typed(['5', '.', '2', '.']), '5.2');
      },
    );

    test('two decimals at most: the third digit is not typed', () {
      expect(typed(['5', '4', '.', '2', '0', '7']), '54.20');
    });

    test('seven whole digits at most, the point still opens the cents', () {
      expect(typed(['1', '2', '3', '4', '5', '6', '7', '8']), '1234567');
      expect(typed(['1', '2', '3', '4', '5', '6', '7', '.', '5']), '1234567.5');
    });

    test('back takes the last key off, down to nothing', () {
      expect(typed(['5', '4', '.', '2', 'back']), '54.');
      expect(typed(['5', '4', '.', 'back']), '54');
      expect(typed(['5', 'back']), '');
      expect(typed(['back', 'back']), '');
    });

    test('back out of "0." leaves the zero, back again leaves nothing', () {
      expect(typed(['.', 'back']), '0');
      expect(typed(['.', 'back', 'back']), '');
    });
  });

  group('amountOf', () {
    test('an empty amount is nothing, a bare point is the whole part', () {
      expect(amountOf(''), 0);
      expect(amountOf('54.'), 54);
      expect(amountOf('0.5'), 0.5);
      expect(amountOf('54.20'), 54.2);
    });
  });

  group('amountEntryText', () {
    test('a scanned or prefilled amount comes back as two decimals', () {
      expect(amountEntryText(54.2), '54.20');
      expect(amountEntryText(12), '12.00');
    });

    test('and goes back to the same number', () {
      expect(amountOf(amountEntryText(1234.56)), 1234.56);
    });
  });

  group('tileDate', () {
    final now = DateTime(2026, 12, 14, 18);
    String label(DateTime d) =>
        tileDate(d, now, today: 'Oggi', yesterday: 'Ieri', locale: 'it');

    test('today and yesterday are said in words', () {
      expect(label(DateTime(2026, 12, 14, 7)), 'Oggi');
      expect(label(DateTime(2026, 12, 13, 23, 59)), 'Ieri');
    });

    test('any other day is the day and the short month', () {
      expect(label(DateTime(2026, 12, 9)), '9 dic');
      expect(label(DateTime(2026, 9, 26)), '26 set');
    });

    test('another year says the year too', () {
      expect(label(DateTime(2025, 12, 31)), '31 dic 2025');
    });
  });

  group('typicalSpend', () {
    Transaction tx(
      double amount, {
      String description = 'Esselunga',
      String type = 'expense',
      double othersShare = 0,
    }) => Transaction(
      id: '$amount$description$type',
      accountId: 'a',
      amount: amount,
      date: DateTime(2026, 12, 1),
      description: description,
      category: 'Spesa',
      type: type,
      othersShare: othersShare,
    );

    test('is the mean of what the same merchant cost before', () {
      expect(typedSpend([tx(-54.20), tx(-52)]), closeTo(53.1, 1e-9));
    });

    test(
      'knows nothing from a single time: that is a price, not an average',
      () {
        expect(typedSpend([tx(-54.20)]), isNull);
        expect(typedSpend(const []), isNull);
      },
    );

    test('reads the merchant without caring for case or edge spaces', () {
      expect(
        typicalSpend('  esselunga ', [
          tx(-50),
          tx(-60, description: 'ESSELUNGA'),
        ]),
        55,
      );
    });

    test('leaves out other merchants, incomes and transfers', () {
      expect(
        typicalSpend('Esselunga', [
          tx(-50),
          tx(-60),
          tx(-500, description: 'Conad'),
          tx(900, type: 'income'),
          tx(-70, type: 'transfer'),
        ]),
        55,
      );
    });

    test('counts a shared dinner for the owner\'s part only', () {
      // 100 with 75 owed by the others is 25 to the owner: (25 + 35) / 2.
      expect(
        typicalSpend('Esselunga', [tx(-100, othersShare: 75), tx(-35)]),
        30,
      );
    });

    test('nothing typed, nothing to say', () {
      expect(
        typicalSpend('', [tx(-50, description: ''), tx(-60, description: '')]),
        isNull,
      );
      expect(typicalSpend('   ', [tx(-50), tx(-60)]), isNull);
    });
  });

  // The knob of "in quanti": eight notches on three quarters of a turn, the first
  // at the lower left and the last at the lower right.
  group('the split knob', () {
    test('the notches stand where the board draws them', () {
      expect(splitAngle(1), -135);
      expect(splitAngle(8), 135);
      // 3 is the upper left, 4 and 5 sit either side of the top.
      expect(splitAngle(3), closeTo(-57.86, 0.01));
      expect(splitAngle(4), closeTo(-19.29, 0.01));
      expect(splitAngle(5), closeTo(19.29, 0.01));
    });

    test('a finger at a notch finds that notch', () {
      for (var n = 1; n <= 8; n++) {
        expect(splitCountAt(splitAngle(n)), n);
      }
    });

    test('between two notches the nearer wins', () {
      expect(splitCountAt(splitAngle(3) + 10), 3);
      expect(splitCountAt(splitAngle(3) + 25), 4);
      expect(splitCountAt(splitAngle(6) - 25), 5);
    });

    test('the quarter turn at the bottom goes to the nearer end', () {
      expect(splitCountAt(-170), 1);
      expect(splitCountAt(170), 8);
    });
  });

  group('the date wheel', () {
    final today = DateTime(2026, 12, 14, 9, 30);
    final first = DateTime(2020);

    test('a step moves by calendar days and keeps the time of day', () {
      final day = DateTime(2026, 12, 9, 18, 45);
      expect(shiftDay(day, -3, first, today), DateTime(2026, 12, 6, 18, 45));
      expect(shiftDay(day, 4, first, today), DateTime(2026, 12, 13, 18, 45));
    });

    test('it never goes past today, which is today as it is', () {
      expect(shiftDay(DateTime(2026, 12, 12), 7, first, today), today);
      expect(shiftDay(today, 1, first, today), today);
    });

    test('on today already it stays as it is, whatever the time says', () {
      // 9:00 today, the clock at 9:30: turning on must not rewrite the minute.
      expect(
        shiftDay(DateTime(2026, 12, 14, 9), 1, first, today),
        DateTime(2026, 12, 14, 9),
      );
    });

    test('an evening moved onto today is held at now, not in the future', () {
      expect(shiftDay(DateTime(2026, 12, 13, 23), 1, first, today), today);
    });

    test('it never goes before the first day', () {
      expect(shiftDay(DateTime(2020, 1, 3), -7, first, today), first);
    });

    test('a night of daylight saving is still one calendar day', () {
      // Europe/Rome springs forward on 29 March 2026; the day count is a
      // calendar one, whatever the hours between two midnights.
      expect(
        shiftDay(DateTime(2026, 3, 28, 12), 2, first, today),
        DateTime(2026, 3, 30, 12),
      );
    });

    test('a slow turn moves a day, a quick one a week, either way', () {
      expect(wheelDays(120), 1);
      expect(wheelDays(-120), 1);
      expect(wheelDays(700), 7);
      expect(wheelDays(-700), 7);
    });
  });

  // The knob writes through the editor's own rules (finance_math), never a
  // second implementation: same figures as `splitShare` / all advanced.
  group('othersShareOf', () {
    test(
      'a dinner of 129 for three: the others owe 86, the owner keeps 43',
      () {
        expect(othersShareOf(129, 3), 86);
        expect(129 - othersShareOf(129, 3), 43);
      },
    );

    test('an offered share stays in the owner\'s part', () {
      expect(othersShareOf(129, 3, offered: 1), 43);
      expect(othersShareOf(129, 3, offered: 2), 0);
    });

    test('alone, nobody owes anything', () {
      expect(othersShareOf(129, 1), 0);
    });

    test(
      'all advanced: the others owe the whole amount, whatever the table',
      () {
        expect(othersShareOf(129, 3, offered: 1, all: true), 129);
        expect(othersShareOf(129, 1, all: true), 129);
        expect(othersShareOf(0, 3, all: true), 0);
      },
    );

    test('an expense is stored negative: the sign does not matter', () {
      expect(othersShareOf(-129, 3), 86);
      expect(othersShareOf(-129, 1, all: true), 129);
    });
  });

  group('clampOffered', () {
    test('an offer never reaches the whole table', () {
      expect(clampOffered(5, 3), 2);
      expect(clampOffered(-1, 3), 0);
      expect(clampOffered(1, 3), 1);
      expect(clampOffered(1, 1), 0);
    });
  });
}

double? typedSpend(List<Transaction> history) =>
    typicalSpend('Esselunga', history);
