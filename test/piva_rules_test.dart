import 'package:budgetti/core/piva_rules.dart';
import 'package:budgetti/models/piva.dart';
import 'package:flutter_test/flutter_test.dart';

/// The rules of the Partita IVA screens, as pure functions over the engine's
/// calendar. Today is Monday 14 December 2026, the day of `PartitaIVA.png`; the
/// figures are the board's, worked out by hand.
void main() {
  final today = DateTime(2026, 12, 14);

  PivaDeadline row(
    String label,
    DateTime? due,
    double amount, {
    bool estimated = false,
    DateTime? paid,
    String? id,
    String key = '',
  }) => PivaDeadline(
    key: key,
    kind: 'contributi',
    label: label,
    dueDate: due,
    amount: amount,
    estimated: estimated,
    paidDate: paid,
    paymentId: id,
    note: '',
  );

  // The board's calendar. Official: the INPS saldo on the 16th. Estimates: five
  // in 2027 (three on 30 June, two on 30 November) and a November 2026 acconto
  // nobody recorded. Paid: two.
  final inps = row('Contributi INPS, saldo', DateTime(2026, 12, 16), 1240);
  final jun1 = row(
    'Imposta, primo acconto',
    DateTime(2027, 6, 30),
    507.38,
    estimated: true,
  );
  final jun2 = row(
    'Contributi, saldo',
    DateTime(2027, 6, 30),
    3245.67,
    estimated: true,
  );
  final jun3 = row(
    'Contributi, primo acconto',
    DateTime(2027, 6, 30),
    3589.93,
    estimated: true,
  );
  final nov1 = row(
    'Imposta, secondo acconto',
    DateTime(2027, 11, 30),
    507.38,
    estimated: true,
  );
  final nov2 = row(
    'Contributi, secondo acconto',
    DateTime(2027, 11, 30),
    3589.93,
    estimated: true,
  );
  final lost = row(
    'Imposta, secondo acconto',
    DateTime(2026, 11, 30),
    686.75,
    estimated: true,
  );
  final paid1 = row(
    'Contributi, secondo acconto',
    DateTime(2026, 11, 30),
    2864.57,
    paid: DateTime(2026, 11, 30),
  );
  final paid2 = row(
    'Contributi, saldo 2025',
    DateTime(2026, 6, 30),
    7161.43,
    paid: DateTime(2026, 6, 30),
  );
  final board = [lost, paid2, paid1, inps, jun1, jun2, jun3, nov1, nov2];

  group('the next deadline', () {
    test('the board: the INPS saldo of the 16th', () {
      expect(nextPivaDeadline(board, today), same(inps));
    });

    test(
      'the nearest unpaid day from today on, never a past, undated or paid one',
      () {
        final overdue = row('overdue', DateTime(2026, 6, 1), 10, id: 'a');
        final unrecorded = row(
          'unrecorded',
          DateTime(2026, 6, 5),
          10,
          estimated: true,
        );
        final undated = row('undated', null, 10, id: 'b');
        final paid = row(
          'paid',
          DateTime(2026, 6, 20),
          10,
          paid: DateTime(2026, 6, 2),
          id: 'c',
        );
        final later = row('later', DateTime(2026, 9, 1), 10, estimated: true);
        final dueToday = row(
          'today',
          DateTime(2026, 6, 10, 18),
          10,
          estimated: true,
        );
        final nextYear = row(
          'next year',
          DateTime(2027, 1, 10),
          10,
          estimated: true,
        );
        final june = DateTime(2026, 6, 10);

        // Not in day order: the nearest wins, today included.
        final rows = [
          overdue,
          unrecorded,
          undated,
          paid,
          later,
          nextYear,
          dueToday,
        ];
        expect(nextPivaDeadline(rows, june), same(dueToday));
        expect(
          nextPivaDeadline([
            overdue,
            unrecorded,
            undated,
            paid,
            later,
            nextYear,
          ], june),
          same(later),
        );
        expect(
          nextPivaDeadline([overdue, unrecorded, undated, paid], june),
          isNull,
        );
        expect(nextPivaDeadline(const [], june), isNull);
        // Two on the same day: the first of the list.
        final twin = row('twin', DateTime(2026, 9, 1), 10, estimated: true);
        expect(nextPivaDeadline([twin, later], june), same(twin));

        // A deadline of 0 € ("acconto non dovuto") asks for nothing: it is never
        // "next" (the Home's key and the reminders skip it the same way).
        final nothing = row('nothing', DateTime(2026, 6, 15), 0);
        expect(nextPivaDeadline([nothing, later], june), same(later));
        expect(nextPivaDeadline([nothing], june), isNull);
      },
    );
  });

  group('the day ruler of the display', () {
    test('the board: December, today the 14th, the deadline the 16th', () {
      final r = dayRuler(inps, today);
      expect(r.month, DateTime(2026, 12));
      expect(r.days, 31);
      expect(r.today, 14);
      expect(r.due, 16);
      expect(r.showFirst, isTrue);
      expect(r.showLast, isTrue);
    });

    test('a deadline in another month: that month, no "today" tick', () {
      final r = dayRuler(jun1, today);
      expect(r.month, DateTime(2027, 6));
      expect(r.days, 30);
      expect(r.today, isNull);
      expect(r.due, 30);
    });

    test('nothing next: this month, with today only', () {
      final r = dayRuler(null, today);
      expect(r.month, DateTime(2026, 12));
      expect(r.today, 14);
      expect(r.due, isNull);
    });

    test('a deadline today is one tick on both', () {
      final r = dayRuler(row('a', DateTime(2026, 12, 14), 10), today);
      expect(r.today, 14);
      expect(r.due, 14);
    });

    test('the end labels give way to a mark that would sit on them', () {
      final early = dayRuler(
        row('a', DateTime(2026, 12, 3), 10),
        DateTime(2026, 12, 1),
      );
      expect(early.showFirst, isFalse);
      expect(early.showLast, isTrue);
      // the 30th of a 31-day month, and of a 30-day one
      expect(
        dayRuler(row('b', DateTime(2026, 12, 30), 10), today).showLast,
        isFalse,
      );
      expect(
        dayRuler(row('c', DateTime(2027, 6, 29), 10), today).showLast,
        isFalse,
      );
      expect(
        dayRuler(row('d', DateTime(2027, 6, 27), 10), today).showLast,
        isTrue,
      );
    });
  });

  group('the three tiles', () {
    test(
      'the board: 1.240 in December (1), nothing late, 686,75 not recorded (1)',
      () {
        final t = scadenzeTiles(board, today);
        expect(t.month, DateTime(2026, 12));
        expect(t.monthSum, 1240);
        expect(t.monthCount, 1);
        expect(t.overdue, 0);
        expect(t.overdueCount, 0);
        expect(t.unrecorded, 686.75);
        expect(t.unrecordedCount, 1);
      },
    );

    test(
      'with nothing before June the first tile is June: three rows, summed to the cent',
      () {
        final t = scadenzeTiles([lost, jun1, jun2, jun3, nov1, nov2], today);
        expect(t.month, DateTime(2027, 6));
        expect(t.monthSum, 7342.98);
        expect(t.monthCount, 3);
      },
    );

    test(
      'late is the official past ones only: an unrecorded estimate is not late',
      () {
        final late = row('late', DateTime(2026, 12, 1), 700, id: 'a');
        final late2 = row('late2', DateTime(2026, 5, 1), 50.5, id: 'b');
        final t = scadenzeTiles([late, late2, lost, inps], today);
        expect(t.overdue, 750.5);
        expect(t.overdueCount, 2);
        expect(t.unrecorded, 686.75);
        expect(t.unrecordedCount, 1);
      },
    );

    test('nothing to come: this month, at zero', () {
      final t = scadenzeTiles([paid1, lost], today);
      expect(t.month, DateTime(2026, 12));
      expect(t.monthSum, 0);
      expect(t.monthCount, 0);
    });

    test('a paid row and a row with no day are not "by the month"', () {
      final undated = row('undated', null, 100, id: 'u');
      final t = scadenzeTiles([inps, undated, paid1], today);
      expect(t.monthSum, 1240);
      expect(t.monthCount, 1);
    });
  });

  group('"Poi": what follows, by day', () {
    test(
      'the board: 30 June (3 items, 7.342,98) and 30 November (2, 4.097,31) of 2027',
      () {
        final groups = thenGroups(board, today);
        expect(groups, hasLength(1));
        expect(groups.single.year, 2027);
        final [june, november] = groups.single.days;
        expect(june.day, DateTime(2027, 6, 30));
        expect(june.count, 3);
        expect(june.sum, 7342.98);
        expect(june.official, isFalse);
        expect(november.day, DateTime(2027, 11, 30));
        expect(november.count, 2);
        expect(november.sum, 4097.31);
      },
    );

    test('a group is official only when every row in it is', () {
      final a = row('a', DateTime(2027, 2, 16), 100, id: 'a');
      final b = row('b', DateTime(2027, 2, 16), 50, id: 'b');
      final c = row('c', DateTime(2027, 3, 16), 10, id: 'c');
      final d = row('d', DateTime(2027, 3, 16), 10, estimated: true);
      final [feb, mar] = thenGroups([inps, a, b, c, d], today).single.days;
      expect(feb.official, isTrue);
      expect(
        mar.official,
        isFalse,
        reason: 'a sum with an estimate in it is an estimate',
      );
    });

    test(
      'the other rows on the day of the next one still follow it; a new year is a new section',
      () {
        final sameDay = row('same', DateTime(2026, 12, 16), 5, estimated: true);
        final groups = thenGroups([inps, sameDay, jun1], today);
        expect([for (final g in groups) g.year], [2026, 2027]);
        expect(groups.first.days.single.day, DateTime(2026, 12, 16));
        expect(groups.first.days.single.count, 1);
        expect(groups.first.days.single.sum, 5);
      },
    );

    test('a day the lamp rule lights (an official one within the week) says so',
        () {
      final official = row('official', DateTime(2026, 12, 18), 80, id: 'o');
      final far = row('far', DateTime(2027, 3, 31), 80, id: 'f');
      final estimate = row(
        'estimate',
        DateTime(2026, 12, 19),
        80,
        estimated: true,
      );
      final groups = thenGroups([inps, official, estimate, far], today);
      final days = {for (final d in groups.expand((g) => g.days)) d.day: d};
      expect(days[DateTime(2026, 12, 18)]!.lit, isTrue);
      expect(days[DateTime(2026, 12, 19)]!.lit, isFalse, reason: 'an estimate');
      expect(days[DateTime(2027, 3, 31)]!.lit, isFalse, reason: 'not yet near');
    });

    test('paid, past and undated rows are not "then"; no next, no list', () {
      final undated = row('undated', null, 100, id: 'u');
      expect(thenGroups([inps, undated, paid1, lost], today), isEmpty);
      expect(thenGroups(const [], today), isEmpty);
    });
  });

  group('"Tutte le scadenze": the sections', () {
    test(
      'the board: six to pay (the official one first), one not recorded, two paid',
      () {
        final s = deadlineSections(board, today);
        expect(s.toPay, [inps, jun1, jun2, jun3, nov1, nov2]);
        expect(s.unrecorded, [lost]);
        expect(s.paid, [paid1, paid2], reason: 'the latest payment first');
      },
    );

    test('an official overdue row is to pay, in the engine\'s order', () {
      final late = row('late', DateTime(2026, 12, 1), 700, id: 'late');
      final s = deadlineSections([late, inps], today);
      expect(s.toPay, [late, inps]);
    });

    test(
      'the paid ones: by payment day, latest first; the same day by due day; no day last',
      () {
        final a = row(
          'a',
          DateTime(2026, 2, 16),
          1,
          paid: DateTime(2026, 2, 10),
          id: 'a',
        );
        final b = row(
          'b',
          DateTime(2026, 3, 16),
          1,
          paid: DateTime(2026, 3, 5),
          id: 'b',
        );
        final c = row(
          'c',
          DateTime(2026, 4, 20),
          1,
          paid: DateTime(2026, 3, 5),
          id: 'c',
        );
        final d = row('d', null, 1, paid: DateTime(2026, 3, 5), id: 'd');
        final paid = deadlineSections([a, b, c, d], today).paid;
        expect(paid, [c, b, d, a]);
      },
    );

    test(
      'a row with no day is last of the ones to pay, as the engine gave it',
      () {
        final undated = row('undated', null, 250, id: 'u');
        expect(deadlineSections([inps, jun1, undated], today).toPay, [
          inps,
          jun1,
          undated,
        ]);
      },
    );
  });

  group('the sign of a row (the lamp rule, drawn)', () {
    DeadlineSign sign(PivaDeadline d) => deadlineSign(d, today);

    test('paid is a check, whatever else it is', () {
      expect(sign(paid1), DeadlineSign.paid);
    });

    test(
      'an official one within the week is lit; official but far, or 0 €, is only official',
      () {
        expect(sign(inps), DeadlineSign.lit);
        expect(
          sign(row('far', DateTime(2027, 3, 16), 100, id: 'f')),
          DeadlineSign.official,
        );
        expect(
          sign(row('zero', DateTime(2026, 12, 16), 0, id: 'z')),
          DeadlineSign.official,
        );
      },
    );

    test('an official one past its day is lit (overdue)', () {
      expect(
        sign(row('late', DateTime(2026, 12, 1), 700, id: 'l')),
        DeadlineSign.lit,
      );
    });

    test(
      'an estimate is hollow, near or not; a past one nobody recorded is neutral',
      () {
        expect(sign(jun1), DeadlineSign.estimate);
        expect(
          sign(row('near', DateTime(2026, 12, 16), 10, estimated: true)),
          DeadlineSign.estimate,
        );
        expect(sign(lost), DeadlineSign.unrecorded);
      },
    );
  });

  test(
    'the check key of a row: everything unpaid but an estimate still to come',
    () {
      bool key(PivaDeadline d) => showsMarkPaid(d, today);
      expect(key(inps), isTrue, reason: 'official, lit');
      expect(
        key(row('far', DateTime(2027, 3, 16), 100, id: 'f')),
        isTrue,
        reason: 'official, paid ahead',
      );
      expect(
        key(row('late', DateTime(2026, 12, 1), 700, id: 'l')),
        isTrue,
        reason: 'overdue',
      );
      expect(key(row('undated', null, 250, id: 'u')), isTrue);
      expect(
        key(lost),
        isTrue,
        reason: 'past and never recorded: most likely paid',
      );
      expect(key(jun1), isFalse, reason: 'an estimate that is not due yet');
      expect(key(paid1), isFalse);
    },
  );

  test(
    'the year of a day is written when it is not this year, or when the row is long past',
    () {
      expect(dayShowsYear(DateTime(2026, 12, 16), today), isFalse);
      expect(dayShowsYear(DateTime(2027, 6, 30), today), isTrue);
      expect(dayShowsYear(DateTime(2025, 6, 30), today), isTrue);
      expect(dayShowsYear(DateTime(2026, 11, 30), today, past: true), isTrue);
    },
  );

  group('compensi against the year before', () {
    test('the board: 22% more than 2025, at the same date', () {
      final l = pctLine(
        pct: 22.0,
        running: true,
        noStretch: false,
        noPrev: false,
      );
      expect(l.kind, PctKind.up);
      expect(l.percent, 22);
      expect(l.sameDate, isTrue);
    });

    test('less, and a concluded year does not say "at the same date"', () {
      final l = pctLine(
        pct: -12.4,
        running: false,
        noStretch: false,
        noPrev: false,
      );
      expect(l.kind, PctKind.down);
      expect(l.percent, 12);
      expect(l.sameDate, isFalse);
    });

    test('within half a point it is the same', () {
      for (final p in [0.0, 0.5, -0.5, 0.3]) {
        expect(
          pctLine(pct: p, running: true, noStretch: false, noPrev: false).kind,
          PctKind.flat,
          reason: '$p',
        );
      }
      expect(
        pctLine(pct: 0.6, running: true, noStretch: false, noPrev: false).kind,
        PctKind.up,
      );
    });

    test(
      'nothing to compare with: new (a real zero before), the declared year before, or nothing',
      () {
        expect(
          pctLine(
            pct: null,
            running: true,
            noStretch: false,
            noPrev: false,
          ).kind,
          PctKind.fresh,
        );
        expect(
          pctLine(
            pct: null,
            running: true,
            noStretch: true,
            noPrev: false,
          ).kind,
          PctKind.priorDeclared,
        );
        expect(
          pctLine(
            pct: null,
            running: true,
            noStretch: false,
            noPrev: true,
          ).kind,
          PctKind.none,
        );
      },
    );

    test('Italian elides the article before 1, 8, 11 and 80 to 89', () {
      for (final p in [1, 8, 11, 80, 81, 89]) {
        expect(percentElides(p), isTrue, reason: '$p');
      }
      for (final p in [0, 2, 10, 12, 18, 22, 79, 90, 100]) {
        expect(percentElides(p), isFalse, reason: '$p');
      }
    });
  });

  group('the limit of the forfettario', () {
    test('the board: 85.000 − 50.100 = mancano 34.900', () {
      final l = limitReading(50100, 2026);
      expect(l.limit, 85000);
      expect(l.exit, 100000);
      expect(l.remaining, 34900);
      expect(l.over, isFalse);
      expect(l.fill, closeTo(0.5894, 0.0001));
    });

    test(
      'the dark board: 85.000 − 48.173,08 is 36.826,92, said as 36.827 (never "0 left" while under)',
      () {
        expect(limitReading(48173.08, 2026).remaining, 36827);
        expect(limitReading(84999.6, 2026).remaining, 1);
      },
    );

    test(
      'exactly on the limit is not over; a cent past it is, by the euro rounded up',
      () {
        final on = limitReading(85000, 2026);
        expect(on.over, isFalse);
        expect(on.remaining, 0);
        expect(on.fill, 1);
        final past = limitReading(90000.5, 2026);
        expect(past.over, isTrue);
        expect(past.remaining, 5001);
        expect(past.fill, 1);
      },
    );

    test('no compensi: the whole limit', () {
      final l = limitReading(0, 2026);
      expect(l.remaining, 85000);
      expect(l.fill, 0);
    });
  });

  group('the year ruler', () {
    test('from the opening year to the current one, when they fit', () {
      expect(pivaYears(2026, 2023, today), [2023, 2024, 2025, 2026]);
      expect(pivaYears(2026, 2026, today), [2026]);
    });

    test('an opening year in the future leaves only the current year', () {
      expect(pivaYears(2026, 2028, today), [2026]);
    });

    test(
      'five at most; walking back keeps the chosen one two from the right edge',
      () {
        expect(pivaYears(2026, 2018, today), [2022, 2023, 2024, 2025, 2026]);
        expect(pivaYears(2024, 2018, today), [2022, 2023, 2024, 2025, 2026]);
        expect(pivaYears(2022, 2018, today), [2020, 2021, 2022, 2023, 2024]);
      },
    );

    test(
      'never before the opening year: the window fills to the right instead',
      () {
        expect(pivaYears(2018, 2018, today), [2018, 2019, 2020, 2021, 2022]);
      },
    );

    test(
      'a swipe moves a year, inside the opening year and the current one',
      () {
        expect(stepPivaYear(2025, 1, 2023, today), 2026);
        expect(stepPivaYear(2026, 1, 2023, today), 2026);
        expect(stepPivaYear(2024, -1, 2023, today), 2023);
        expect(stepPivaYear(2023, -1, 2023, today), 2023);
      },
    );
  });

  group('the receipts', () {
    test(
      'the integrativo: what the bank credited, less what is to remit, is the compensi',
      () {
        final rows = integrativoReceipt(
          bank: 50100,
          toRemit: 1926.92,
          compensi: 48173.08,
        );
        expect([for (final r in rows) r.sign], ['', '−', '=']);
        expect(
          [for (final r in rows) r.kind],
          [ReceiptKind.bank, ReceiptKind.integrativo, ReceiptKind.compensi],
        );
        expect([for (final r in rows) r.amount], [50100, 1926.92, 48173.08]);
        expect([for (final r in rows) r.bold], [false, false, true]);
        expect([for (final r in rows) r.rule], [false, false, true]);
      },
    );

    test(
      'the tax, step by step: 50.100 × 67% − 14.130,57 = 19.436,43, × 5% = 971,82',
      () {
        final e = PivaYear(
          year: 2026,
          revenue: 50100,
          grossIncome: 33567,
          contributionsPaid: 14130.57,
          taxable: 19436.43,
          tax: 971.82,
          contributions: 8750.92,
          net: 40377.26,
        );
        final rows = taxReceipt(e, coefficient: 67, ratePct: 5);
        expect([for (final r in rows) r.sign], ['', '×', '−', '=', '×']);
        expect(
          [for (final r in rows) r.kind],
          [
            ReceiptKind.compensi,
            ReceiptKind.gross,
            ReceiptKind.contributions,
            ReceiptKind.taxable,
            ReceiptKind.tax,
          ],
        );
        expect(
          [for (final r in rows) r.amount],
          [50100, 33567, 14130.57, 19436.43, 971.82],
        );
        expect(rows[1].percent, 67);
        expect(rows[4].percent, 5);
        expect(
          [for (final r in rows) r.bold],
          [false, false, false, true, false],
        );
        expect(
          [for (final r in rows) r.rule],
          [false, false, false, true, false],
        );
      },
    );
  });

  group('where the euro goes', () {
    PivaYear year({
      required double revenue,
      required double tax,
      required double contributions,
    }) => PivaYear(
      year: 2026,
      revenue: revenue,
      grossIncome: 0,
      contributionsPaid: 0,
      taxable: 0,
      tax: tax,
      contributions: contributions,
      net: revenue - tax - contributions,
    );

    test(
      'the board: 81% of the compensi is yours; 40.377,26 | 8.750,92 | 971,82',
      () {
        final s = netStack(
          year(revenue: 50100, tax: 971.82, contributions: 8750.92),
        )!;
        expect(s.net, 40377.26);
        expect(s.keptPercent, 81);
        expect(s.netShare, closeTo(0.806, 0.001));
        expect(s.contributionsShare, closeTo(0.175, 0.001));
        expect(s.taxShare, closeTo(0.019, 0.001));
      },
    );

    test(
      'more owed than collected: nothing is yours, and the bar splits what is owed',
      () {
        final s = netStack(year(revenue: 1000, tax: 0, contributions: 3000))!;
        expect(s.net, -2000);
        expect(s.keptPercent, 0);
        expect(s.netShare, 0);
        expect(s.contributionsShare, 1);
        expect(s.taxShare, 0);
      },
    );

    test('no compensi at all: no percentage to say', () {
      final s = netStack(year(revenue: 0, tax: 0, contributions: 3000))!;
      expect(s.keptPercent, isNull);
      expect(s.contributionsShare, 1);
    });

    test('nothing at all: no bar', () {
      expect(netStack(year(revenue: 0, tax: 0, contributions: 0)), isNull);
    });
  });

  group('back to the estimate', () {
    final now = DateTime(2026, 6, 10);
    // A made-up artigiani profile with no income: the calendar is the twelve
    // fixed quarterly rates.
    const profile = PivaProfileData(
      atecoCode: '62.01',
      coefficient: 67,
      startYear: 2020,
      startupRate: false,
      fundType: 'artigiani',
      fundName: '',
      subjectiveRate: 0,
      integrativeRate: 0,
      minSubjective: 0,
      minIntegrative: 0,
      inpsReduction: false,
      incomeCategories: ['Freelance'],
    );

    PivaPaymentData payment(String id, {String key = '', DateTime? due}) =>
        PivaPaymentData(
          id: id,
          key: key,
          kind: 'contributi',
          label: 'Rata',
          dueDate: due ?? DateTime(2026, 7, 1),
          amount: 100,
          paidDate: null,
          note: '',
        );

    test('only a saved row that replaces an estimate', () {
      bool canRevert(PivaPaymentData p) {
        final d = deadlines(profile, const [], [
          p,
        ], now).firstWhere((r) => r.paymentId == p.id);
        return canRevertToEstimate(profile, const [], [p], d, now);
      }

      // A saved row on the key of an estimate: take it away and the estimate is back.
      expect(canRevert(payment('p1', key: '2026:contributi_fissi2')), isTrue);
      // Added by hand: no key, nothing to go back to.
      expect(canRevert(payment('p2')), isFalse);
      // A key the calendar no longer generates (four years back).
      expect(
        canRevert(
          payment(
            'p3',
            key: '2022:contributi_fissi2',
            due: DateTime(2022, 8, 22),
          ),
        ),
        isFalse,
      );
      // The integrativo of a profile that has none.
      expect(
        canRevert(payment('p4', key: '2026:contributi_integrativo')),
        isFalse,
      );
      // An estimate has no saved row.
      final estimate = deadlines(
        profile,
        const [],
        const [],
        now,
      ).firstWhere((r) => r.estimated);
      expect(estimate.paymentId, isNull);
      expect(
        canRevertToEstimate(profile, const [], const [], estimate, now),
        isFalse,
      );
    });
  });

  group('a title broken where the board breaks it', () {
    test('the space nearest the middle becomes the line break', () {
      expect(
        balancedBreak('Il registro non copre tutto il 2025'),
        'Il registro non\ncopre tutto il 2025',
      );
      expect(
        balancedBreak("The ledger doesn't cover all of 2025"),
        "The ledger doesn't\ncover all of 2025",
      );
    });

    test('two words or fewer are left whole', () {
      expect(balancedBreak('Partita IVA'), 'Partita IVA');
      expect(balancedBreak('Scadenze'), 'Scadenze');
    });
  });
}
