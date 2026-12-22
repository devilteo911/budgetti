import 'package:budgetti/core/database/database.dart' show AppDatabase;
import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/keypad.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/features/piva/piva_declared_screen.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/models/piva.dart'
    show PivaProfileData, PivaProfileInput;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/load_geist.dart';
import 'fixtures/piva_form_pump.dart';

const _year = 2025;
final _start = DateTime(2025, 3, 1, 12);

PivaProfileInput _gs({Map<String, double?> declared = const {}}) =>
    PivaProfileInput(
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
      incomeCategories: const ['Freelance'],
      declaredIncome: declared,
      fundYear: 0,
      under35: false,
    );

/// *L'anno prima* (KitPartitaIVA.png, *Scrivere l'anno prima*): last year's gross
/// on the keypad of Aggiungi, the sentence about what the ledger knows, *Dal
/// registro* in the extra slot and *Salva*. The rule of the amount is
/// `declaredFromForm`'s (`piva_test.dart`); what is checked here is the entry:
/// what it says, what it answers and, from the missing-year card, what it writes.
void main() {
  setUpAll(() async {
    ensureSqlite();
    await loadGeist();
  });

  final en = AppLocalizationsEn();

  /// The entry as the profile opens it (`writeTo` null: it only answers) or as
  /// the card of Stima does (`write`: it writes the answer into the stored profile).
  Future<({AppDatabase db, FormFinance finance, NavigatorState navigator})>
  pump(
    WidgetTester tester, {
    String initial = '',
    DateTime? start,
    double? figure,
    bool cassa = false,
    bool write = false,
    PivaProfileInput? stored,
    bool fail = false,
    Size size = const Size(384, 853),
  }) => pumpPivaForm(
    tester,
    stored: stored,
    fail: fail,
    size: size,
    build: (PivaProfileData? existing) => Builder(
      builder: (context) => PivaDeclaredScreen(
        year: _year,
        initial: initial,
        ledgerStart: start,
        ledgerFigure: figure,
        cassa: cassa,
        writeTo: write ? existing : null,
      ),
    ),
  );

  Finder key(String k) => find.byKey(Keypad.keyOf(k));
  final screen = find.byType(PivaDeclaredScreen);

  Future<void> press(WidgetTester tester, String keys) async {
    for (final k in keys.split('')) {
      await tester.tap(key(k == '<' ? 'back' : k));
      await tester.pump();
    }
  }

  Finder inDisplay(String text) => find.descendant(
    of: find.byType(InstrumentDisplay),
    matching: find.text(text),
  );

  bool lampOn(WidgetTester tester) => tester
      .widget<Lamp>(
        find.descendant(
          of: find.byType(InstrumentDisplay),
          matching: find.byType(Lamp),
        ),
      )
      .on;

  testWidgets(
    'the board: the year, the figure typed on the keypad, the sentence about the ledger, the lamp lit',
    (tester) async {
      await pump(tester, start: _start, figure: 35100);

      expect(find.text(en.pivaDeclEntryTitle), findsOneWidget);
      expect(find.text(en.pivaDeclEntryLabel('$_year')), findsOneWidget);
      expect(lampOn(tester), isTrue);
      expect(
        find.text(
          '${en.pivaDeclEntryGross('no')} ${en.pivaDeclEntryStart('March 1, 2025', '$_year', '€35,100')}',
        ),
        findsOneWidget,
      );

      await press(tester, '41600');

      expect(inDisplay('41,600'), findsOneWidget);
      expect(inDisplay('€'), findsOneWidget);
    },
  );

  testWidgets('the figure takes decimals as Aggiungi does', (tester) async {
    await pump(tester);

    await press(tester, '1234.5');
    expect(inDisplay('1,234.5'), findsOneWidget);

    await press(tester, '6<<');
    expect(inDisplay('1,234.'), findsOneWidget);
  });

  testWidgets('a cassa says the gross includes the integrativo', (
    tester,
  ) async {
    await pump(tester, start: _start, figure: 0, cassa: true);

    expect(find.textContaining(en.pivaDeclEntryGross('yes')), findsOneWidget);
  });

  testWidgets('with no profile behind it the sentence has no figure to quote', (
    tester,
  ) async {
    await pump(tester, start: _start);

    expect(
      find.textContaining(en.pivaDeclEntryStartOnly('March 1, 2025')),
      findsOneWidget,
    );
  });

  testWidgets('an empty ledger says so', (tester) async {
    await pump(tester);

    expect(find.textContaining(en.pivaDeclEntryEmpty), findsOneWidget);
  });

  testWidgets('in Italian the board says it word for word', (tester) async {
    final h = await pumpPivaForm(
      tester,
      locale: const Locale('it'),
      build: (_) => PivaDeclaredScreen(
        year: _year,
        initial: '',
        ledgerStart: _start,
        ledgerFigure: 35100,
      ),
    );
    expect(h.navigator, isNotNull);

    expect(find.text("L'anno prima"), findsOneWidget);
    expect(find.text('Compensi 2025'), findsOneWidget);
    expect(
      find.text(
        "Come nella dichiarazione dei redditi. Il registro comincia il 1° marzo 2025 e per quell'anno segna 35.100\u00a0€.",
      ),
      findsOneWidget,
    );
    expect(find.text('Dal registro'), findsOneWidget);
    expect(find.text('Salva'), findsOneWidget);
  });

  // ── from the profile: it only answers ─────────────────────────────────────

  /// The entry pushed from a button, the way the profile opens it, with what it
  /// answers kept in [answer] ('none yet' until it closes).
  Future<({ValueNotifier<String?> answer, FormFinance finance})> pushed(
    WidgetTester tester, {
    String initial = '',
  }) async {
    final answer = ValueNotifier<String?>('none yet');
    addTearDown(answer.dispose);
    final h = await pumpPivaForm(
      tester,
      build: (_) => Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () async {
              answer.value = await Navigator.of(context).push<String>(
                MaterialPageRoute(
                  builder: (_) => PivaDeclaredScreen(
                    year: _year,
                    initial: initial,
                    ledgerStart: _start,
                    ledgerFigure: 0,
                  ),
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return (answer: answer, finance: h.finance);
  }

  testWidgets('Salva answers the typed text and closes', (tester) async {
    final h = await pushed(tester);

    await press(tester, '1234.5');
    await tester.tap(key('save'));
    await tester.pumpAndSettle();

    expect(screen, findsNothing);
    expect(h.answer.value, '1234.5');
    expect(h.finance.saves, 0, reason: 'only the profile screen writes');
  });

  testWidgets('"Dal registro" answers an empty text and closes', (
    tester,
  ) async {
    final h = await pushed(tester, initial: '30000');

    await tester.tap(key('scan'));
    await tester.pumpAndSettle();

    expect(screen, findsNothing);
    expect(h.answer.value, '');
    expect(h.finance.saves, 0);
  });

  testWidgets('the entry opens on the figure it is given', (tester) async {
    await pushed(tester, initial: '30000');

    expect(inDisplay('30,000'), findsOneWidget);
  });

  testWidgets('closing after typing asks first; untouched it closes at once', (
    tester,
  ) async {
    await pump(tester, initial: '30000');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(screen, findsNothing);

    await pump(tester, initial: '30000');
    await press(tester, '1');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Discard changes?'), findsOneWidget);
    expect(screen, findsOneWidget);
  });

  // ── from the missing-year card: it writes ─────────────────────────────────

  Future<Map<String, double?>?> declaredOf(
    WidgetTester tester,
    AppDatabase db,
  ) async {
    final rows = (await tester.runAsync(
      () => db.select(db.pivaProfiles).get(),
    ))!;
    return rows.single.declaredIncome;
  }

  testWidgets(
    'Salva writes the number for the year, the other years stay, and closes',
    (tester) async {
      final h = await pump(
        tester,
        write: true,
        stored: _gs(declared: {'2023': 999.0}),
      );

      await press(tester, '1234.5');
      await tester.tap(key('save'));
      await tester.pumpAndSettle();

      expect(screen, findsNothing);
      expect(h.finance.saves, 1);
      expect(await declaredOf(tester, h.db), {'2023': 999.0, '2025': 1234.5});
    },
  );

  testWidgets(
    '"Dal registro" writes null for the year: an answer, from the ledger',
    (tester) async {
      final h = await pump(
        tester,
        write: true,
        stored: _gs(declared: {'2023': 999.0}),
      );

      await tester.tap(key('scan'));
      await tester.pumpAndSettle();

      expect(screen, findsNothing);
      final declared = await declaredOf(tester, h.db);
      expect(declared, {'2023': 999.0, '2025': null});
      expect(declared!.containsKey('2025'), isTrue);
    },
  );

  testWidgets('an empty Salva is refused on the display and writes nothing', (
    tester,
  ) async {
    final h = await pump(tester, write: true, stored: _gs());

    await tester.tap(key('save'));
    await tester.pumpAndSettle();

    expect(find.text(en.pivaDeclFieldError('$_year')), findsOneWidget);
    expect(screen, findsOneWidget);
    expect(h.finance.saves, 0);

    await press(tester, '1');
    expect(find.text(en.pivaDeclFieldError('$_year')), findsNothing);
  });

  testWidgets(
    'the other years are merged as they are when Salva is tapped, not as the profile was opened',
    (tester) async {
      final h = await pump(
        tester,
        write: true,
        stored: _gs(declared: {'2023': 999.0}),
      );
      // a sync brings another year's answer while the entry is open
      await tester.runAsync(
        () => FinanceService(
          h.db,
          'u',
        ).savePivaProfile(_gs(declared: {'2023': 999.0, '2022': 555.0})),
      );

      await press(tester, '7');
      await tester.tap(key('save'));
      await tester.pumpAndSettle();

      expect(await declaredOf(tester, h.db), {
        '2023': 999.0,
        '2022': 555.0,
        '2025': 7.0,
      });
    },
  );

  testWidgets(
    'a failing write says so in a toast, keeps the figure and stays; it can be tried again',
    (tester) async {
      final h = await pump(tester, write: true, stored: _gs(), fail: true);

      await press(tester, '88');
      await tester.tap(key('save'));
      await tester.pumpAndSettle();

      expect(
        find.text('Error saving profile: Something went wrong. Try again.'),
        findsOneWidget,
      );
      expect(inDisplay('88'), findsOneWidget);
      expect(screen, findsOneWidget);
      expect(h.finance.saves, 1);

      // the toast stands over the foot of the screen for a few seconds
      await tester.pump(const Duration(seconds: 8));
      await tester.pumpAndSettle();
      await tester.tap(key('save'));
      await tester.pumpAndSettle();
      expect(h.finance.saves, 2);
    },
  );

  testWidgets(
    'the display, the keypad and Salva are in place on a 384 dp phone',
    (tester) async {
      await pump(tester);

      final display = tester.getRect(find.byType(InstrumentDisplay));
      expect(display.left, 14);
      expect(display.right, 384 - 14);
      expect(tester.getRect(key('1')).top, greaterThan(display.bottom));
      expect(tester.getRect(key('save')).bottom, lessThanOrEqualTo(853));
      expect(tester.getSize(key('scan')).height, greaterThanOrEqualTo(48));
    },
  );
}
