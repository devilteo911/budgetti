import 'package:budgetti/core/piva_form_rules.dart';
import 'package:budgetti/models/piva.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

/// The rules of the Partita IVA edit screens (*Una scadenza*, *Il profilo*,
/// *L'anno prima*), pure: what the display says, which rule a form broke, what a
/// tile reads. Today is Monday 14 December 2026, the day of `PartitaIVA.png`.
void main() {
  final today = DateTime(2026, 12, 14);

  PivaDeadline row({
    String key = '2026:contributi_saldo',
    bool estimated = false,
    DateTime? paid,
    String? id,
    String kind = 'contributi',
  }) => PivaDeadline(
    key: key,
    kind: kind,
    label: 'Contributi INPS, saldo',
    dueDate: DateTime(2026, 12, 16),
    amount: 1240,
    estimated: estimated,
    paidDate: paid,
    paymentId: id,
    note: '',
  );

  group('deadlineOrigin: the label on top of the display', () {
    test('a saved row is the accountant\'s: "Scadenza ufficiale"', () {
      expect(deadlineOrigin(row(id: 'p1')), DeadlineOrigin.official);
    });

    test('a calendar row nobody has confirmed is still a "Stima"', () {
      expect(deadlineOrigin(row(estimated: true)), DeadlineOrigin.estimate);
    });

    test('no row at all is a new deadline', () {
      expect(deadlineOrigin(null), DeadlineOrigin.fresh);
    });
  });

  group(
    'deadlineFormLit: the lamp of the display follows the home\'s rule',
    () {
      bool lit({
        PivaDeadline? of,
        String amount = '1240.00',
        DateTime? due,
        bool paid = false,
        bool useDue = true,
      }) => deadlineFormLit(
        row: of,
        amount: amount,
        due: useDue ? (due ?? DateTime(2026, 12, 16)) : null,
        paid: paid,
        today: today,
      );

      test('the board: an official deadline two days away is lit', () {
        expect(lit(of: row(id: 'p1')), isTrue);
      });

      test('an estimate never lights it, however near', () {
        expect(lit(of: row(estimated: true)), isFalse);
      });

      test('a deadline of 0 € never does: "acconto non dovuto"', () {
        expect(
          lit(
            of: row(id: 'p1'),
            amount: '0',
          ),
          isFalse,
        );
        expect(
          lit(
            of: row(id: 'p1'),
            amount: '0.',
          ),
          isFalse,
        );
      });

      test(
        'an official one more than a week away is not lit, at a week it is',
        () {
          expect(
            lit(
              of: row(id: 'p1'),
              due: DateTime(2026, 12, 22),
            ),
            isFalse,
          );
          expect(
            lit(
              of: row(id: 'p1'),
              due: DateTime(2026, 12, 21),
            ),
            isTrue,
          );
        },
      );

      test('an official one past its day and unpaid is lit', () {
        expect(
          lit(
            of: row(id: 'p1'),
            due: DateTime(2026, 11, 30),
          ),
          isTrue,
        );
      });

      test('marked paid, it is not, near or past', () {
        expect(lit(of: row(id: 'p1'), paid: true), isFalse);
        expect(
          lit(
            of: row(id: 'p1'),
            due: DateTime(2026, 11, 30),
            paid: true,
          ),
          isFalse,
        );
      });

      test('a past estimate being typed over stays neutral', () {
        expect(
          lit(of: row(estimated: true), due: DateTime(2026, 11, 30)),
          isFalse,
        );
      });

      test('a new, hand-made deadline is the owner\'s own: official', () {
        expect(lit(of: null), isTrue);
        expect(lit(of: null, due: DateTime(2027, 6, 30)), isFalse);
      });

      test('no day or no amount yet: nothing to light', () {
        expect(lit(of: row(id: 'p1'), useDue: false), isFalse);
        expect(
          lit(
            of: row(id: 'p1'),
            amount: '',
          ),
          isFalse,
        );
      });
    },
  );

  group('deadlineIssue: the first rule broken, in field order', () {
    DeadlineIssue? issue({
      String amount = '25',
      DateTime? due,
      bool labelRequired = false,
      String label = '',
      bool noDue = false,
    }) => deadlineIssue(
      amount: amount,
      due: noDue ? null : (due ?? DateTime(2026, 12, 16)),
      labelRequired: labelRequired,
      label: label,
    );

    test('a complete calendar deadline breaks nothing', () {
      expect(issue(), isNull);
    });

    test('an empty amount is refused, zero is an answer', () {
      expect(issue(amount: ''), DeadlineIssue.amount);
      expect(issue(amount: '0'), isNull);
      expect(issue(amount: '0.'), isNull);
      expect(issue(amount: '12.5'), isNull);
    });

    test('a number that is no amount is refused', () {
      for (final bad in ['-5', 'abc', 'Infinity', 'NaN']) {
        expect(issue(amount: bad), DeadlineIssue.amount, reason: bad);
      }
    });

    test('the amount comes before the day, the day before the label', () {
      expect(
        issue(amount: '', noDue: true, labelRequired: true),
        DeadlineIssue.amount,
      );
      expect(issue(noDue: true, labelRequired: true), DeadlineIssue.due);
      expect(issue(labelRequired: true), DeadlineIssue.label);
    });

    test('a hand-made deadline needs a label that is not only spaces', () {
      expect(issue(labelRequired: true, label: '   '), DeadlineIssue.label);
      expect(issue(labelRequired: true, label: 'Bollo'), isNull);
    });

    test('a calendar deadline carries its own label: none is asked', () {
      expect(issue(label: ''), isNull);
    });
  });

  group(
    'storedKind: the server keeps text, anything but contributi is imposta',
    () {
      test('the two kinds and whatever else a row may hold', () {
        expect(storedKind('contributi'), 'contributi');
        expect(storedKind('imposta'), 'imposta');
        expect(storedKind(''), 'imposta');
        expect(storedKind('rata'), 'imposta');
      });
    },
  );

  group('entryFigure: what the keypad typed reads on the display', () {
    String? f(String typed, {String group = '.', String decimal = ','}) =>
        entryFigure(typed, group: group, decimal: decimal);

    test('nothing typed is no figure', () {
      expect(f(''), isNull);
    });

    test('the board\'s figures, thousands grouped', () {
      expect(f('1240.00'), '1.240,00');
      expect(f('41000'), '41.000');
      expect(f('1234567.89'), '1.234.567,89');
    });

    test('small ones are left alone', () {
      expect(f('0'), '0');
      expect(f('999'), '999');
      expect(f('25.5'), '25,5');
    });

    test('a decimal key just pressed shows its separator', () {
      expect(f('12.'), '12,');
      expect(f('0.'), '0,');
    });

    test('English writes it the other way round', () {
      expect(f('1240.50', group: ',', decimal: '.'), '1,240.50');
      expect(f('41000', group: ',', decimal: '.'), '41,000');
    });
  });

  group('startupLine: what stands under "Aliquota al 5%"', () {
    ({StartupLine kind, int? year}) line(
      String start,
      String fund, {
      bool reduction = false,
    }) => startupLine(startYear: start, fund: fund, reduction: reduction);

    test('the board: opened in 2023 the 5% runs to 2027, the fifth year', () {
      final l = line('2023', 'gestione_separata');
      expect(l.kind, StartupLine.until);
      expect(l.year, 2027);
    });

    test('a cassa reads the same', () {
      expect(line('2019', 'cassa').year, 2023);
    });

    test(
      'artigiani and commercianti with the 35% reduction say it generally',
      () {
        for (final fund in ['artigiani', 'commercianti']) {
          final l = line('2023', fund, reduction: true);
          expect(l.kind, StartupLine.reduced, reason: fund);
          expect(l.year, isNull, reason: fund);
        }
      },
    );

    test('artigiani without the reduction are dated like the rest', () {
      expect(line('2023', 'artigiani').year, 2027);
    });

    test('the reduction means nothing for a fund that has none', () {
      expect(line('2023', 'gestione_separata', reduction: true).year, 2027);
    });

    test('no year yet (empty or not a year): nothing to date', () {
      expect(line('', 'gestione_separata').kind, StartupLine.reduced);
      expect(line('20', 'gestione_separata').kind, StartupLine.reduced);
      expect(line('abcd', 'gestione_separata').kind, StartupLine.reduced);
    });
  });

  group('isMinisterial: "ministeriale" under the coefficient', () {
    test('the code\'s group and the same number in the tile', () {
      expect(isMinisterial('62.01.00', '67'), isTrue);
      expect(isMinisterial('62.01.00', '67,0'), isTrue);
      expect(isMinisterial('62.01.00', '67.00'), isTrue);
    });

    test('another number, an empty one or an unreadable one is not', () {
      expect(isMinisterial('62.01.00', '78'), isFalse);
      expect(isMinisterial('62.01.00', ''), isFalse);
      expect(isMinisterial('62.01.00', 'abc'), isFalse);
    });

    test('a code with no group has nothing to be ministerial against', () {
      expect(isMinisterial('', '67'), isFalse);
      expect(isMinisterial('9', '67'), isFalse);
    });
  });

  group(
    'coefficientAfterAteco: the code fills the coefficient, a typed one stays',
    () {
      test('an empty coefficient takes the code\'s group', () {
        final r = coefficientAfterAteco(
          code: '62.01.00',
          coefficient: '',
          prefilled: null,
        );
        expect(r.fill, 67);
        expect(r.prefilled, 67);
      });

      test('a coefficient the code put there follows the next code', () {
        final r = coefficientAfterAteco(
          code: '69.20',
          coefficient: '67',
          prefilled: 67,
        );
        expect(r.fill, 78);
        expect(r.prefilled, 78);
      });

      test('one typed by hand is never overwritten', () {
        final r = coefficientAfterAteco(
          code: '69.20',
          coefficient: '50',
          prefilled: 67,
        );
        expect(r.fill, isNull);
        expect(r.prefilled, 67);
      });

      test('a code with no group leaves everything as it is', () {
        final r = coefficientAfterAteco(
          code: '9',
          coefficient: '67',
          prefilled: 67,
        );
        expect(r.fill, isNull);
        expect(r.prefilled, 67);
      });

      test('the number is what counts: "67,0" is still the prefilled 67', () {
        final r = coefficientAfterAteco(
          code: '69.20',
          coefficient: '67,0',
          prefilled: 67,
        );
        expect(r.fill, 78);
        expect(r.prefilled, 78);
      });
    },
  );

  group('declaredNote: what the entry says of the ledger', () {
    test('the board: it starts on a day and says a figure for the year', () {
      final n = declaredNote(ledgerStart: DateTime(2025, 3, 1), figure: 35100);
      expect(n.kind, DeclaredNote.start);
      expect(n.start, DateTime(2025, 3, 1));
      expect(n.figure, 35100);
    });

    test('an empty ledger has nothing to say', () {
      final n = declaredNote(ledgerStart: null, figure: 0);
      expect(n.kind, DeclaredNote.empty);
      expect(n.start, isNull);
    });

    test('a start with no profile behind it has no figure to quote', () {
      final n = declaredNote(ledgerStart: DateTime(2025, 3, 1), figure: null);
      expect(n.kind, DeclaredNote.startOnly);
      expect(n.start, DateTime(2025, 3, 1));
    });
  });

  group('profileInputOf: a stored profile as the write takes it', () {
    const stored = PivaProfileData(
      atecoCode: '69.20',
      coefficient: 78,
      startYear: 2019,
      startupRate: true,
      fundType: 'cassa',
      fundName: 'Cassa Test',
      subjectiveRate: 10.5,
      integrativeRate: 4,
      minSubjective: 1234.56,
      minIntegrative: 50,
      inpsReduction: true,
      incomeCategories: ['Freelance', 'Salary'],
      declaredIncome: {'2024': 999.0},
    );

    test('every field as it is, the declared map replaced', () {
      final i = profileInputOf(stored, {'2024': 999.0, '2025': null});
      expect(i.atecoCode, '69.20');
      expect(i.coefficient, 78);
      expect(i.startYear, 2019);
      expect(i.startupRate, isTrue);
      expect(i.fundType, 'cassa');
      expect(i.fundName, 'Cassa Test');
      expect(i.subjectiveRate, 10.5);
      expect(i.integrativeRate, 4);
      expect(i.minSubjective, 1234.56);
      expect(i.minIntegrative, 50);
      expect(i.inpsReduction, isTrue);
      expect(i.incomeCategories, ['Freelance', 'Salary']);
      expect(i.declaredIncome, {'2024': 999.0, '2025': null});
      expect(i.declaredIncome.containsKey('2025'), isTrue);
    });
  });

  group('withoutDeclared: the profile as the ledger alone would read it', () {
    const stored = PivaProfileData(
      atecoCode: '62.01',
      coefficient: 67,
      startYear: 2020,
      startupRate: false,
      fundType: 'gestione_separata',
      fundName: '',
      subjectiveRate: 0,
      integrativeRate: 0,
      minSubjective: 0,
      minIntegrative: 0,
      inpsReduction: false,
      incomeCategories: ['Freelance'],
      declaredIncome: {'2025': 41600.0, '2024': null, '2023': 999.0},
    );

    test('takes that year out, null answers included, and no other', () {
      final p = withoutDeclared(stored, 2025);
      expect(p.declaredIncome, {'2024': null, '2023': 999.0});
      expect(
        withoutDeclared(stored, 2024).declaredIncome.containsKey('2024'),
        isFalse,
      );
    });

    test('leaves the stored profile and every other field as they were', () {
      final p = withoutDeclared(stored, 2025);
      expect(stored.declaredIncome.containsKey('2025'), isTrue);
      expect(p.atecoCode, '62.01');
      expect(p.coefficient, 67);
      expect(p.startYear, 2020);
      expect(p.fundType, 'gestione_separata');
      expect(p.incomeCategories, ['Freelance']);
    });

    test('the figure is then the ledger\'s, not the declared one', () {
      // no ledger income: with the answer it reads 41,600, without it 0
      expect(compensiForYear(stored, const [], 2025), 41600);
      expect(compensiForYear(withoutDeclared(stored, 2025), const [], 2025), 0);
    });
  });

  test(
    'the last year of the 5% is the engine\'s: five years, the opening one included',
    () {
      const p = PivaProfileData(
        atecoCode: '62.01',
        coefficient: 67,
        startYear: 2023,
        startupRate: true,
        fundType: 'gestione_separata',
        fundName: '',
        subjectiveRate: 0,
        integrativeRate: 0,
        minSubjective: 0,
        minIntegrative: 0,
        inpsReduction: false,
        incomeCategories: ['Freelance'],
        declaredIncome: {},
      );
      final until = startupLine(
        startYear: '2023',
        fund: 'gestione_separata',
        reduction: false,
      ).year!;

      expect(taxRate(p, until), 0.05);
      expect(taxRate(p, until + 1), 0.15);
    },
  );

  group(
    'ledgerGross: what the ledger says for the year, as the bank paid it',
    () {
      PivaProfileData fund(String type, {double integrative = 0}) =>
          PivaProfileData(
            atecoCode: '62.01',
            coefficient: 67,
            startYear: 2020,
            startupRate: false,
            fundType: type,
            fundName: '',
            subjectiveRate: type == 'cassa' ? 25 : 0,
            integrativeRate: integrative,
            minSubjective: 0,
            minIntegrative: 0,
            inpsReduction: false,
            incomeCategories: const ['Freelance'],
            // an answer for 2025 must not hide what the ledger says
            declaredIncome: const {'2025': 999.0},
          );

      Transaction credit(double amount, DateTime date) => Transaction(
        id: 'c${date.month}',
        accountId: 'a1',
        amount: amount,
        date: date,
        description: '',
        category: 'Freelance',
        type: 'income',
      );

      final txns = [
        credit(10400, DateTime(2025, 3, 10, 12)),
        credit(26000, DateTime(2025, 9, 10, 12)),
      ];

      test('a fund without integrativo: the gross is the compensi', () {
        expect(ledgerGross(fund('gestione_separata'), txns, 2025), 36400);
      });

      test('a cassa at 4%: the gross banked, integrativo included', () {
        // 36,400 banked = 35,000 compensi + 1,400 integrativo; the field asks for
        // the 36,400 ("lordo, come arrivato in banca")
        expect(ledgerGross(fund('cassa', integrative: 4), txns, 2025), 36400);
      });

      test('an empty ledger says nothing', () {
        expect(ledgerGross(fund('cassa', integrative: 4), const [], 2025), 0);
      });
    },
  );
}
