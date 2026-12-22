import 'dart:async' show Completer;

import 'package:budgetti/core/database/database.dart'
    show AppDatabase, PivaProfile;
import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/core/widgets/instrument/keypad.dart';
import 'package:budgetti/core/widgets/instrument/switch.dart';
import 'package:budgetti/core/widgets/instrument/tile.dart';
import 'package:budgetti/features/piva/piva_entry_sheet.dart';
import 'package:budgetti/features/piva/piva_profile_screen.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/models/piva.dart' show PivaProfileInput;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/load_geist.dart';
import 'fixtures/piva_form_pump.dart';

// The screen's clock: it asks about 2025 (and the older years are 2023 and back).
final _now = DateTime(2026, 12, 14, 12);
const _prev = 2025;
const _older = 2023;

const _atecoError = 'Enter the ATECO code as digits and dots, like 62.01.00.';

// Made-up profiles, saved before the screen opens on them.
const _cassa = PivaProfileInput(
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
  inpsReduction: false,
  incomeCategories: ['Freelance', 'Salary'],
  declaredIncome: {},
  fundYear: 0,
  under35: false,
);
const _artigiani = PivaProfileInput(
  atecoCode: '43.21.01',
  coefficient: 86,
  startYear: 2021,
  startupRate: false,
  fundType: 'artigiani',
  fundName: '',
  subjectiveRate: 0,
  integrativeRate: 0,
  minSubjective: 0,
  minIntegrative: 0,
  inpsReduction: true,
  incomeCategories: ['Salary'],
  declaredIncome: {},
  fundYear: 0,
  under35: false,
);

/// A valid Gestione Separata profile (the screen can save it as it is) holding
/// [declaredIncome].
PivaProfileInput _gs({
  int startYear = 2020,
  Map<String, double?> declaredIncome = const {},
  List<String> categories = const ['Freelance'],
}) => PivaProfileInput(
  atecoCode: '62.01',
  coefficient: 67,
  startYear: startYear,
  startupRate: false,
  fundType: 'gestione_separata',
  fundName: '',
  subjectiveRate: 0,
  integrativeRate: 0,
  minSubjective: 0,
  minIntegrative: 0,
  inpsReduction: false,
  incomeCategories: categories,
  declaredIncome: declaredIncome,
  fundYear: 0,
  under35: false,
);

/// *Il profilo* (PartitaIVA.png, KitPartitaIVA.png): the first broken rule shown
/// under the tile it is about, the fields that follow the fund, the coefficient
/// suggested by the ATECO code, what a save writes (once) and what an untouched
/// one leaves, last year's income through its own entry, the failed save and the
/// discard guard. The rules themselves are `parseProfileForm`'s and
/// `declaredFromForm`'s, tested in `piva_test.dart`.
void main() {
  setUpAll(() async {
    ensureSqlite();
    await loadGeist();
  });

  final en = AppLocalizationsEn();
  final declaredLabel = en.pivaDeclFieldLabel('$_prev');

  /// The screen over an in-memory database, a tall phone by default so the whole
  /// page is in reach; [stored] is saved first and the screen opens on it.
  Future<({AppDatabase db, FormFinance finance})> pump(
    WidgetTester tester, {
    PivaProfileInput? stored,
    Locale locale = const Locale('en'),
    bool fail = false,
    Completer<void>? gate,
    Size size = const Size(384, 1500),
  }) async {
    final h = await pumpPivaForm(
      tester,
      stored: stored,
      locale: locale,
      fail: fail,
      gate: gate,
      size: size,
      build: (existing) => PivaProfileScreen(existing: existing, now: _now),
    );
    return (db: h.db, finance: h.finance);
  }

  final screen = find.byType(PivaProfileScreen);
  final save = find.byKey(PivaProfileKeys.save);

  Finder tile(Key key) => find.byKey(key);
  InstrumentTile tileOf(WidgetTester tester, Key key) =>
      tester.widget<InstrumentTile>(find.byKey(key));

  /// What a tile says as its value ('' for an empty one: the placeholder).
  String valueOf(WidgetTester tester, Key key) {
    final t = tileOf(tester, key);
    return t.placeholder ? '' : t.value;
  }

  /// Opens a tile's entry sheet, types [text] and takes it with *Fatto*.
  Future<void> enter(WidgetTester tester, Key key, String text) async {
    await tester.ensureVisible(tile(key));
    await tester.tap(tile(key));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(PivaEntryKeys.field), text);
    await tester.pump();
    await tester.tap(find.byKey(PivaEntryKeys.done));
    await tester.pumpAndSettle();
  }

  Future<void> pickFund(WidgetTester tester, String fund) async {
    await tester.tap(find.byKey(PivaProfileKeys.fund(fund)));
    await tester.pumpAndSettle();
  }

  /// Last year's income through its own entry: the keypad, then *Salva*.
  Future<void> declare(WidgetTester tester, String keys) async {
    await tester.ensureVisible(tile(PivaProfileKeys.declared));
    await tester.tap(tile(PivaProfileKeys.declared));
    await tester.pumpAndSettle();
    for (final k in keys.split('')) {
      // '<' is the back key
      await tester.tap(find.byKey(Keypad.keyOf(k == '<' ? 'back' : k)));
      await tester.pump();
    }
    await tester.tap(find.byKey(Keypad.keyOf('save')));
    await tester.pumpAndSettle();
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
  }

  /// What a Gestione Separata profile needs: a code (which fills 67), an opening
  /// year and one income category.
  Future<void> fillValid(WidgetTester tester) async {
    await enter(tester, PivaProfileKeys.ateco, '62.01.00');
    await enter(tester, PivaProfileKeys.startYear, '2020');
    await tester.tap(tile(PivaProfileKeys.categories));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(PivaProfileKeys.category('Freelance')));
    await tester.pump();
    await tester.tap(find.text(en.addDone));
    await tester.pumpAndSettle();
  }

  Future<List<PivaProfile>> rowsOf(WidgetTester tester, AppDatabase db) async =>
      (await tester.runAsync(() => db.select(db.pivaProfiles).get()))!;

  void expectRow(PivaProfile row, PivaProfileInput want) {
    expect(row.isDeleted, isFalse);
    expect(row.atecoCode, want.atecoCode);
    expect(row.coefficient, want.coefficient);
    expect(row.startYear, want.startYear);
    expect(row.startupRate, want.startupRate);
    expect(row.fundType, want.fundType);
    expect(row.fundName, want.fundName);
    expect(row.subjectiveRate, want.subjectiveRate);
    expect(row.integrativeRate, want.integrativeRate);
    expect(row.minSubjective, want.minSubjective);
    expect(row.minIntegrative, want.minIntegrative);
    expect(row.inpsReduction, want.inpsReduction);
    expect(row.incomeCategories, want.incomeCategories);
    expect(row.declaredIncome, want.declaredIncome);
  }

  testWidgets(
    'an empty form shows the first broken rule under its tile; the next edit clears it',
    (tester) async {
      final h = await pump(tester);

      await tapSave(tester);

      expect(find.text(_atecoError), findsOneWidget);
      expect(tileOf(tester, PivaProfileKeys.ateco).flagged, isTrue);
      expect(find.byType(SnackBar), findsNothing);
      expect(h.finance.saves, 0);
      expect(screen, findsOneWidget);

      await enter(tester, PivaProfileKeys.ateco, '6');

      expect(find.text(_atecoError), findsNothing);
      expect(tileOf(tester, PivaProfileKeys.ateco).flagged, isFalse);
    },
  );

  testWidgets('the same message in Italian', (tester) async {
    await pump(tester, locale: const Locale('it'));

    await tapSave(tester);

    expect(
      find.text('Inserisci il codice ATECO con cifre e punti, come 62.01.00.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'a message above the fold is scrolled into view when Save is refused',
    (tester) async {
      await pump(tester, stored: _cassa, size: const Size(384, 600));
      await enter(tester, PivaProfileKeys.ateco, '');

      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();

      final message = tester.getRect(find.byKey(PivaProfileKeys.message));
      expect(message.top, greaterThanOrEqualTo(0));
      expect(message.bottom, lessThanOrEqualTo(600));
    },
  );

  testWidgets('the cassa fields and the INPS reduction follow the fund', (
    tester,
  ) async {
    await pump(tester);
    final cassaOnly = [
      PivaProfileKeys.fundName,
      PivaProfileKeys.subjective,
      PivaProfileKeys.integrative,
      PivaProfileKeys.minSubjective,
      PivaProfileKeys.minIntegrative,
    ];

    for (final k in [...cassaOnly, PivaProfileKeys.reduction]) {
      expect(find.byKey(k), findsNothing, reason: '$k');
    }
    expect(find.text(en.pivaProfileIntegrativoNote), findsNothing);
    // Last year's amount is there for every fund; only its note names the integrativo.
    expect(find.text(en.pivaDeclFieldNote), findsOneWidget);
    expect(find.text(en.pivaDeclFieldNoteCassa), findsNothing);

    await pickFund(tester, 'cassa');

    for (final k in cassaOnly) {
      expect(find.byKey(k), findsOneWidget, reason: '$k');
    }
    expect(find.text(en.pivaProfileIntegrativoNote), findsOneWidget);
    expect(find.byKey(PivaProfileKeys.reduction), findsNothing);
    expect(find.text(en.pivaDeclFieldNote), findsNothing);
    expect(find.text(en.pivaDeclFieldNoteCassa), findsOneWidget);

    await pickFund(tester, 'artigiani');

    for (final k in cassaOnly) {
      expect(find.byKey(k), findsNothing, reason: '$k');
    }
    expect(find.text(en.pivaProfileIntegrativoNote), findsNothing);
    expect(find.byKey(PivaProfileKeys.reduction), findsOneWidget);
    expect(find.text(en.pivaDeclFieldNote), findsOneWidget);
    expect(find.text(en.pivaDeclFieldNoteCassa), findsNothing);

    await pickFund(tester, 'commercianti');
    expect(find.byKey(PivaProfileKeys.reduction), findsOneWidget);
  });

  testWidgets(
    'the four funds are one choice, the new profile starts on Gestione Separata',
    (tester) async {
      await pump(tester);

      bool on(String fund) => tester
          .widget<Semantics>(
            find
                .ancestor(
                  of: find.byKey(PivaProfileKeys.fund(fund)),
                  matching: find.byType(Semantics),
                )
                .first,
          )
          .properties
          .selected!;

      expect(on('gestione_separata'), isTrue);
      expect(on('cassa'), isFalse);

      await pickFund(tester, 'commercianti');

      expect(on('commercianti'), isTrue);
      expect(on('gestione_separata'), isFalse);
    },
  );

  testWidgets(
    'the ATECO code fills the coefficient, a typed one stays, "Use it" takes the suggestion',
    (tester) async {
      await pump(tester);

      await enter(tester, PivaProfileKeys.ateco, '62.01.00');
      expect(valueOf(tester, PivaProfileKeys.coefficient), '67%');
      // equal to the ministerial group: the tile says so
      expect(find.text(en.pivaProfileMinisterial), findsOneWidget);

      await enter(tester, PivaProfileKeys.coefficient, '50');
      expect(find.text(en.pivaProfileMinisterial), findsNothing);
      await enter(tester, PivaProfileKeys.ateco, '69.20');
      expect(valueOf(tester, PivaProfileKeys.coefficient), '50%');

      await tester.tap(tile(PivaProfileKeys.coefficient));
      await tester.pumpAndSettle();
      expect(find.text('Ministerial group: 78%'), findsOneWidget);
      // "Use it" puts the suggestion in the field; Fatto takes it
      await tester.tap(find.text('Use it'));
      await tester.pump();
      await tester.tap(find.byKey(PivaEntryKeys.done));
      await tester.pumpAndSettle();

      expect(valueOf(tester, PivaProfileKeys.coefficient), '78%');
      expect(find.text(en.pivaProfileMinisterial), findsOneWidget);
    },
  );

  testWidgets('the ATECO entry turns a comma into a point', (tester) async {
    await pump(tester);

    await enter(tester, PivaProfileKeys.ateco, '62,01');

    expect(valueOf(tester, PivaProfileKeys.ateco), '62.01');
  });

  testWidgets(
    'a code with no ministerial group says so on the coefficient entry',
    (tester) async {
      await pump(tester);
      await tester.tap(tile(PivaProfileKeys.coefficient));
      await tester.pumpAndSettle();
      // no code yet: nothing to say about it
      expect(find.text(en.pivaProfileNoGroup), findsNothing);
      await tester.tap(find.byKey(PivaEntryKeys.done));
      await tester.pumpAndSettle();

      await enter(tester, PivaProfileKeys.ateco, '00.00');
      await tester.tap(tile(PivaProfileKeys.coefficient));
      await tester.pumpAndSettle();

      expect(find.text(en.pivaProfileNoGroup), findsOneWidget);
    },
  );

  testWidgets('the 5% rate says until when, or that it is reduced', (
    tester,
  ) async {
    await pump(tester);
    await enter(tester, PivaProfileKeys.startYear, '2023');

    // the switch is off: no year is promised
    expect(find.text(en.pivaProfileStartupUntil('2027')), findsNothing);
    expect(find.text(en.pivaProfileStartupReduced), findsNothing);
    await tester.tap(find.byKey(PivaProfileKeys.startup));
    await tester.pumpAndSettle();
    expect(find.text(en.pivaProfileStartupUntil('2027')), findsOneWidget);

    await pickFund(tester, 'artigiani');
    // the INPS 35% reduction is off: still the year
    expect(find.text(en.pivaProfileStartupUntil('2027')), findsOneWidget);
    await tester.tap(find.byKey(PivaProfileKeys.reduction));
    await tester.pumpAndSettle();

    expect(find.text(en.pivaProfileStartupReduced), findsOneWidget);
  });

  testWidgets('only income categories are offered', (tester) async {
    await pump(tester);

    await tester.tap(tile(PivaProfileKeys.categories));
    await tester.pumpAndSettle();

    expect(find.byKey(PivaProfileKeys.category('Freelance')), findsOneWidget);
    expect(find.byKey(PivaProfileKeys.category('Salary')), findsOneWidget);
    expect(find.byKey(PivaProfileKeys.category('Dining')), findsNothing);
  });

  testWidgets(
    'on edit, a category the profile holds that no longer exists is listed and ticked',
    (tester) async {
      await pump(tester, stored: _gs(categories: ['Freelance', 'Retired']));

      // the row says what is chosen
      expect(find.text('Freelance, Retired'), findsOneWidget);
      await tester.tap(tile(PivaProfileKeys.categories));
      await tester.pumpAndSettle();

      bool? ticked(String name) => tester
          .widget<InstrumentSwitch>(find.byKey(PivaProfileKeys.category(name)))
          .value;
      expect(ticked('Retired'), isTrue);
      expect(ticked('Freelance'), isTrue);
      expect(ticked('Salary'), isFalse);
    },
  );

  testWidgets('a category switched in the sheet is chosen when it closes', (
    tester,
  ) async {
    final h = await pump(tester, stored: _gs());

    await tester.tap(tile(PivaProfileKeys.categories));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(PivaProfileKeys.category('Salary')));
    await tester.pump();
    await tester.tap(find.byKey(PivaProfileKeys.category('Freelance')));
    await tester.pump();
    await tester.tap(find.text(en.addDone));
    await tester.pumpAndSettle();
    expect(find.text('Salary'), findsOneWidget);

    await tapSave(tester);

    expect((await rowsOf(tester, h.db)).single.incomeCategories, ['Salary']);
  });

  testWidgets(
    'two quick taps on Save write once, close the screen and leave the typed values',
    (tester) async {
      final gate = Completer<void>();
      final h = await pump(tester, gate: gate);
      await fillValid(tester);
      await enter(tester, PivaProfileKeys.coefficient, '78,5');

      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pump();
      // The write is in flight and the button a disabled spinner: this tap is lost.
      await tester.tap(save);
      await tester.pump();
      expect(h.finance.saves, 1);

      gate.complete();
      await tester.pumpAndSettle();

      expect(h.finance.saves, 1);
      expect(screen, findsNothing);
      final rows = await rowsOf(tester, h.db);
      expect(rows, hasLength(1));
      expectRow(
        rows.single,
        const PivaProfileInput(
          atecoCode: '62.01.00',
          coefficient: 78.5,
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
          declaredIncome: {},
          fundYear: 0,
          under35: false,
        ),
      );
    },
  );

  testWidgets(
    'a save from the screen keeps the declared income, the null entry included',
    (tester) async {
      final h = await pump(
        tester,
        stored: _gs(declaredIncome: {'2025': 40000.0, '2024': null}),
      );

      await enter(tester, PivaProfileKeys.ateco, '62.02');
      await tapSave(tester);

      expect(h.finance.saves, 1);
      final row = (await rowsOf(tester, h.db)).single;
      expect(row.atecoCode, '62.02');
      expect(row.declaredIncome, {'2025': 40000.0, '2024': null});
      expect(row.declaredIncome!.containsKey('2024'), isTrue);
    },
  );

  testWidgets(
    'a cassa filled in and then switched back to Gestione Separata saves its fields blank',
    (tester) async {
      final h = await pump(tester);
      await fillValid(tester);
      await pickFund(tester, 'cassa');
      await enter(tester, PivaProfileKeys.fundName, 'Cassa Test');
      await enter(tester, PivaProfileKeys.subjective, '10');
      await enter(tester, PivaProfileKeys.integrative, '4');
      await enter(tester, PivaProfileKeys.minSubjective, '100');
      await enter(tester, PivaProfileKeys.minIntegrative, '50');
      await pickFund(tester, 'gestione_separata');

      await tapSave(tester);

      expect(h.finance.saves, 1);
      final row = (await rowsOf(tester, h.db)).single;
      expect(row.fundType, 'gestione_separata');
      expect(row.fundName, '');
      expect(row.subjectiveRate, 0);
      expect(row.integrativeRate, 0);
      expect(row.minSubjective, 0);
      expect(row.minIntegrative, 0);
    },
  );

  for (final (name, want, shown) in [
    (
      'a cassa',
      _cassa,
      {
        PivaProfileKeys.coefficient: '78%',
        PivaProfileKeys.subjective: '10.5%',
        PivaProfileKeys.integrative: '4%',
        PivaProfileKeys.fundName: 'Cassa Test',
      },
    ),
    (
      'an artigiani with the reduction',
      _artigiani,
      {PivaProfileKeys.coefficient: '86%'},
    ),
  ]) {
    testWidgets('saved untouched, $name keeps every value', (tester) async {
      final h = await pump(tester, stored: want);

      // The numbers come back in their shortest form: `78`, never `78.0`.
      for (final MapEntry(:key, :value) in shown.entries) {
        expect(valueOf(tester, key), value, reason: '$key');
      }
      await tapSave(tester);

      expect(h.finance.saves, 1);
      final rows = await rowsOf(tester, h.db);
      expect(rows, hasLength(1));
      expectRow(rows.single, want);
    });
  }

  testWidgets(
    'a failing save says so in a toast and leaves the screen open, ready to retry',
    (tester) async {
      final h = await pump(tester, fail: true);
      await fillValid(tester);

      await tapSave(tester);

      expect(
        find.text('Error saving profile: Something went wrong. Try again.'),
        findsOneWidget,
      );
      expect(screen, findsOneWidget);
      expect(h.finance.saves, 1);

      // Not stuck "saving": the button works again.
      await tapSave(tester);
      expect(h.finance.saves, 2);
    },
  );

  testWidgets('closing a form with edits asks first', (tester) async {
    await pump(tester);
    await enter(tester, PivaProfileKeys.ateco, '62');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Discard changes?'), findsOneWidget);
    expect(screen, findsOneWidget);
  });

  testWidgets(
    'an entry closed without Done changes nothing: not the tile, not the guard',
    (tester) async {
      await pump(tester, stored: _gs());

      await tester.ensureVisible(tile(PivaProfileKeys.ateco));
      await tester.tap(tile(PivaProfileKeys.ateco));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(PivaEntryKeys.field), '99.99');
      await tester.pump();
      // the system's Back, on the sheet: typing is not dropped unasked
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();

      expect(find.byKey(PivaEntryKeys.field), findsNothing);
      expect(valueOf(tester, PivaProfileKeys.ateco), '62.01');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsNothing);
      expect(screen, findsNothing);
    },
  );

  testWidgets('an untouched form closes at once', (tester) async {
    await pump(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Discard changes?'), findsNothing);
    expect(screen, findsNothing);
  });

  // ── last year's amount ────────────────────────────────────────────────────
  // The field's rule is `declaredFromForm`'s (piva_test.dart); what is checked
  // here is the wiring: the figure it starts from, the whole map that goes out,
  // the entry it opens. The keypad types only valid amounts, so the rule's
  // "cannot be read" answer is not reachable from this screen.

  /// Taps Save and returns the declared income the one saved row holds.
  Future<Map<String, double?>?> savedDeclared(
    WidgetTester tester,
    ({AppDatabase db, FormFinance finance}) h,
  ) async {
    await tapSave(tester);
    expect(h.finance.saves, 1);
    return (await rowsOf(tester, h.db)).single.declaredIncome;
  }

  testWidgets(
    "the stored amount for last year fills the tile, and saved untouched every year stays",
    (tester) async {
      final h = await pump(
        tester,
        stored: _gs(declaredIncome: {'$_prev': 41600.0, '$_older': 999.0}),
      );

      expect(tileOf(tester, PivaProfileKeys.declared).label, declaredLabel);
      expect(
        valueOf(tester, PivaProfileKeys.declared),
        '41,600',
      ); // never `41600.0`
      expect(await savedDeclared(tester, h), {
        '$_prev': 41600.0,
        '$_older': 999.0,
      });
    },
  );

  testWidgets(
    'a typed amount is saved for last year and the other years stay',
    (tester) async {
      final h = await pump(
        tester,
        stored: _gs(declaredIncome: {'$_older': 999.0}),
      );

      await declare(tester, '1234.5');

      expect(valueOf(tester, PivaProfileKeys.declared), '1,234.5');
      expect(await savedDeclared(tester, h), {
        '$_older': 999.0,
        '$_prev': 1234.5,
      });
    },
  );

  testWidgets(
    'emptying a stored amount sends last year back to the ledger (null), the other years stay',
    (tester) async {
      final h = await pump(
        tester,
        stored: _gs(declaredIncome: {'$_prev': 30000.0, '$_older': 999.0}),
      );

      await declare(tester, '<<<<<'); // five backspaces, then Salva
      expect(valueOf(tester, PivaProfileKeys.declared), '');

      final declared = await savedDeclared(tester, h);
      expect(declared, {'$_prev': null, '$_older': 999.0});
      expect(
        declared!.containsKey('$_prev'),
        isTrue,
        reason: 'null = from the ledger, an answer',
      );
    },
  );

  testWidgets(
    '"Dal registro" on the entry empties the amount: last year from the ledger',
    (tester) async {
      final h = await pump(
        tester,
        stored: _gs(declaredIncome: {'$_prev': 30000.0}),
      );

      await tester.tap(tile(PivaProfileKeys.declared));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Keypad.keyOf('scan')));
      await tester.pumpAndSettle();

      expect(valueOf(tester, PivaProfileKeys.declared), '');
      expect(await savedDeclared(tester, h), {'$_prev': null});
    },
  );

  // Untouched: a year never answered stays so, one answered "from the ledger"
  // stays so.
  testWidgets('a blank amount leaves a year never answered without a key', (
    tester,
  ) async {
    final h = await pump(tester, stored: _gs());

    final declared = await savedDeclared(tester, h);

    expect(declared ?? const <String, double?>{}, isEmpty);
  });

  testWidgets(
    'a blank amount leaves a year answered "from the ledger" at null',
    (tester) async {
      final h = await pump(
        tester,
        stored: _gs(declaredIncome: {'$_prev': null}),
      );

      final declared = await savedDeclared(tester, h);

      expect(declared, {'$_prev': null});
      expect(declared!.containsKey('$_prev'), isTrue);
    },
  );

  testWidgets(
    "last year's amount is offered whatever the opening year, and a save keeps it",
    (tester) async {
      final h = await pump(
        tester,
        stored: _gs(startYear: _now.year, declaredIncome: {'$_prev': 5000.0}),
      );

      expect(valueOf(tester, PivaProfileKeys.startYear), '${_now.year}');
      expect(valueOf(tester, PivaProfileKeys.declared), '5,000');
      expect(await savedDeclared(tester, h), {'$_prev': 5000.0});
    },
  );

  testWidgets(
    "typing in last year's amount makes the screen dirty: closing asks first",
    (tester) async {
      await pump(tester);
      await declare(tester, '1');

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Discard changes?'), findsOneWidget);
      expect(screen, findsOneWidget);
    },
  );

  testWidgets(
    'an untouched amount carries the stored figure exactly, even past what the tile keeps',
    (tester) async {
      final h = await pump(
        tester,
        stored: _gs(declaredIncome: {'$_prev': 1234.56789}),
      );

      // The tile shows four decimals at most; the figure itself has five.
      expect(valueOf(tester, PivaProfileKeys.declared), '1,234.5679');
      expect(await savedDeclared(tester, h), {'$_prev': 1234.56789});
    },
  );

  testWidgets(
    'the entry opened from the tile carries the stored amount, and says what the ledger knows',
    (tester) async {
      await pump(tester, stored: _gs(declaredIncome: {'$_prev': 41600.0}));

      await tester.tap(tile(PivaProfileKeys.declared));
      await tester.pumpAndSettle();

      expect(find.text(en.pivaDeclEntryTitle), findsOneWidget);
      expect(find.text('41,600'), findsOneWidget);
      // the ledger of the test starts 1 March 2025 and has no income
      expect(
        find.textContaining(
          en.pivaDeclEntryStart('March 1, 2025', '$_prev', '€0'),
        ),
        findsOneWidget,
      );
    },
  );

  // The map is merged into the profile as it is when Save is tapped, not as the
  // screen opened on it (web `PivaProfileForm.tsx:86-93`): an answer another device
  // made meanwhile and a sync brought in must survive, or the old map written back
  // with a newer `lastUpdated` would make it lose last-write-wins.
  Future<void> syncBrings(
    WidgetTester tester,
    AppDatabase db,
    Map<String, double?> declared,
  ) async {
    await tester.runAsync(
      () => FinanceService(
        db,
        'u',
      ).savePivaProfile(_gs(declaredIncome: declared)),
    );
  }

  testWidgets(
    "a figure for another year that a sync brought while the screen was open survives an untouched save",
    (tester) async {
      final h = await pump(
        tester,
        stored: _gs(declaredIncome: {'$_older': 999.0}),
      );
      await syncBrings(tester, h.db, {
        '$_older': 999.0,
        '${_older - 1}': 555.0,
      });

      expect(await savedDeclared(tester, h), {
        '$_older': 999.0,
        '${_older - 1}': 555.0,
      });
    },
  );

  testWidgets(
    "last year's answer a sync brought while the screen was open survives an untouched save",
    (tester) async {
      final h = await pump(tester, stored: _gs());
      await syncBrings(tester, h.db, {'$_prev': 2222.0});

      expect(
        valueOf(tester, PivaProfileKeys.declared),
        isEmpty,
        reason: 'the screen still shows what it opened on',
      );
      expect(await savedDeclared(tester, h), {'$_prev': 2222.0});
    },
  );

  testWidgets(
    'a typed amount keeps the other years a sync brought while the screen was open',
    (tester) async {
      final h = await pump(
        tester,
        stored: _gs(declaredIncome: {'$_older': 999.0}),
      );
      await syncBrings(tester, h.db, {
        '$_older': 999.0,
        '${_older - 1}': 555.0,
      });
      await declare(tester, '1234.5');

      expect(await savedDeclared(tester, h), {
        '$_older': 999.0,
        '${_older - 1}': 555.0,
        '$_prev': 1234.5,
      });
    },
  );

  // ── the board ─────────────────────────────────────────────────────────────

  testWidgets(
    'the board: three tiles level at the top, the coefficient says "ministeriale", Salva at the foot',
    (tester) async {
      await pump(tester, stored: _gs(), size: const Size(384, 853));

      final tiles = [
        for (final k in [
          PivaProfileKeys.ateco,
          PivaProfileKeys.coefficient,
          PivaProfileKeys.startYear,
        ])
          tester.getRect(tile(k)),
      ];
      expect(tiles[0].top, tiles[1].top);
      expect(tiles[1].top, tiles[2].top);
      expect(tiles[0].right, lessThan(tiles[1].left));
      expect(tiles[1].right, lessThan(tiles[2].left));
      // the ministerial caption makes the row 84 dp tall, every tile as high
      expect(tiles[1].height, 84);
      expect(tiles[0].height, 84);
      expect(tiles[2].right, lessThanOrEqualTo(384 - 26));
      expect(find.text(en.pivaProfileMinisterial), findsOneWidget);
      expect(find.text(en.pivaProfileTitle), findsOneWidget);
      // Salva is the page's own amber button, wide
      final button = tester.getRect(save);
      expect(button.left, 26);
      expect(button.width, 384 - 52);
      expect(button.bottom, lessThanOrEqualTo(853));
    },
  );

  testWidgets(
    'a new profile asks for everything and has no ministerial caption',
    (tester) async {
      await pump(tester);

      expect(valueOf(tester, PivaProfileKeys.ateco), '');
      expect(valueOf(tester, PivaProfileKeys.coefficient), '');
      expect(valueOf(tester, PivaProfileKeys.startYear), '');
      expect(find.text(en.pivaProfileMinisterial), findsNothing);
      expect(find.text(en.pivaProfileNoneChosen), findsOneWidget);
      expect(
        find.text(en.pivaDeclFromLedger),
        findsOneWidget,
        reason: 'last year: empty means from the ledger',
      );
      expect(tileOf(tester, PivaProfileKeys.declared).placeholder, isTrue);
    },
  );

  testWidgets('a fund pill is 48 tall to a finger, as every key of the kit', (
    tester,
  ) async {
    await pump(tester);

    for (final fund in [
      'gestione_separata',
      'artigiani',
      'commercianti',
      'cassa',
    ]) {
      expect(
        tester.getSize(find.byKey(PivaProfileKeys.fund(fund))).height,
        greaterThanOrEqualTo(48),
        reason: fund,
      );
    }
  });

  testWidgets(
    'a category is switched by touching its name, not only the switch',
    (tester) async {
      final h = await pump(tester, stored: _gs());

      await tester.tap(tile(PivaProfileKeys.categories));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byKey(PivaProfileKeys.categoryRow('Salary')),
          matching: find.text('Salary'),
        ),
      );
      await tester.pump();
      await tester.tap(find.text(en.addDone));
      await tester.pumpAndSettle();
      await tapSave(tester);

      expect((await rowsOf(tester, h.db)).single.incomeCategories, [
        'Freelance',
        'Salary',
      ]);
    },
  );

  testWidgets('every entry field has a name a screen reader can say', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester);

    await tester.tap(tile(PivaProfileKeys.coefficient));
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.byKey(PivaEntryKeys.field)).label,
      contains("Coefficiente"),
    );
    handle.dispose();
  });

  testWidgets(
    'a stored last-year figure that is no amount reads as "from the ledger" and a new one saves',
    (tester) async {
      // data from the server, which the keypad could never have produced
      final h = await pump(
        tester,
        stored: _gs(declaredIncome: {'$_prev': -5.0}),
      );
      expect(tileOf(tester, PivaProfileKeys.declared).placeholder, isTrue);

      await declare(tester, '1');
      await tapSave(tester);

      expect(h.finance.saves, 1);
      expect((await rowsOf(tester, h.db)).single.declaredIncome, {
        '$_prev': 1.0,
      });
    },
  );
}
