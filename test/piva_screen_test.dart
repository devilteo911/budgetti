import 'dart:async' show Completer, StreamController;

import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/instrument/segments.dart';
import 'package:budgetti/core/widgets/instrument/sheet_skeleton.dart';
import 'package:budgetti/features/piva/piva_format.dart';
import 'package:budgetti/features/piva/piva_income_tab.dart';
import 'package:budgetti/features/piva/piva_parts.dart';
import 'package:budgetti/features/piva/piva_declared_screen.dart';
import 'package:budgetti/features/piva/piva_entry_sheet.dart';
import 'package:budgetti/features/piva/piva_profile_screen.dart';
import 'package:budgetti/core/widgets/instrument/notice.dart';
import 'package:budgetti/features/piva/piva_screen.dart';
import 'package:budgetti/features/piva/piva_view.dart';
import 'package:budgetti/features/stats/widgets/stats_charts.dart';
import 'package:budgetti/features/stats/widgets/stats_parts.dart';
import 'package:budgetti/features/transactions/widgets/month_ruler.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/l10n/app_localizations_it.dart';
import 'package:budgetti/core/piva_rules.dart' show ReceiptKind;
import 'package:budgetti/models/piva.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'fixtures/load_geist.dart';
import 'fixtures/piva_pump.dart';

/// The Partita IVA screen: the shell (head, tabs, the question without a
/// profile), *Compensi* and *Stima* state by state of their board
/// (`PartitaIVA.png`, `KitPartitaIVA.png`), and the missing-year card. The
/// figures of the board are drawn from a view made by hand (the engine's own
/// arithmetic is piva_test.dart's and piva_view_test.dart's), and a few cases run
/// the real derivation over a made-up ledger and check it to the cent. The
/// words that decide what to say are rules (piva_rules_test.dart); here is only
/// that they come out as the board says them.
void main() {
  setUpAll(loadGeist);

  final it = AppLocalizationsIt();
  final en = AppLocalizationsEn();
  // The year the real derivation runs on: `pivaViewProvider` reads the clock.
  final year = DateTime.now().year;

  Future<void> tab(WidgetTester tester, PivaTab t) async {
    await tester.tap(find.byKey(InstrumentSegments.hitKey(t)));
    await tester.pumpAndSettle();
  }

  /// What the 46 figure says, currency included.
  String figure(WidgetTester tester) => tester
      .widget<Text>(find.byKey(StatsReading.figureKey))
      .textSpan!
      .toPlainText();

  Finder tileOf(String label) =>
      find.ancestor(of: find.text(label), matching: find.byType(StatTile));
  Finder inTile(String label, String text) =>
      find.descendant(of: tileOf(label), matching: find.text(text));
  Finder inRow(ReceiptKind k, Finder what) =>
      find.descendant(of: find.byKey(PivaReceipt.rowKey(k)), matching: what);

  group('the shell', () {
    testWidgets(
      'a profile: the title, the pencil, the three tabs, Scadenze chosen',
      (tester) async {
        final handle = tester.ensureSemantics();
        await pumpPiva(tester, view: (_) => boardView());

        expect(find.text('Partita IVA'), findsOneWidget);
        for (final label in [
          it.pivaDlTitle,
          pivaCompensi,
          it.pivaTabEstimate,
        ]) {
          expect(find.text(label), findsWidgets, reason: label);
        }
        expect(find.byKey(PivaKeys.edit), findsOneWidget);
        expect(find.bySemanticsLabel(it.pivaProfileEdit), findsOneWidget);
        expect(
          find.text(it.pivaDlNext),
          findsOneWidget,
          reason: 'Scadenze is the first tab',
        );
        handle.dispose();
      },
    );

    testWidgets('the tabs swap the page', (tester) async {
      await pumpPiva(tester, view: (_) => boardView());

      await tab(tester, PivaTab.income);
      expect(find.text('Compensi 2026'), findsOneWidget);
      expect(find.text(it.pivaDlNext), findsNothing);

      await tab(tester, PivaTab.estimate);
      expect(find.text(it.pivaNetEstimated('2026')), findsOneWidget);

      await tab(tester, PivaTab.deadlines);
      expect(find.text(it.pivaDlNext), findsOneWidget);
    });

    testWidgets(
      'the pencil opens the profile screen on the profile shown, with the screen\'s clock',
      (tester) async {
        final p = pivaProfile(startYear: 2024);
        await pumpPiva(tester, profile: p, view: (_) => boardView());

        await tester.tap(find.byKey(PivaKeys.edit));
        await tester.pumpAndSettle();

        final open = tester.widget<PivaProfileScreen>(
          find.byType(PivaProfileScreen),
        );
        expect(open.existing, same(p));
        expect(open.now, pivaToday);
      },
    );

    testWidgets(
      'no profile: the question, the dimmed display and the button; no pencil, no tabs',
      (tester) async {
        await pumpPiva(tester, noProfile: true);

        expect(find.text(it.pivaEmptyTitle), findsOneWidget);
        expect(find.text('Sei in regime forfettario?'), findsOneWidget);
        expect(find.text(it.pivaEmptyHint), findsOneWidget);
        expect(find.text(it.pivaDlNext), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(InstrumentDisplay.faceKey),
            matching: find.text('––,––'),
          ),
          findsOneWidget,
        );
        final lamp = tester.widget<Lamp>(
          find.descendant(
            of: find.byKey(InstrumentDisplay.faceKey),
            matching: find.byType(Lamp),
          ),
        );
        expect(lamp.on, isFalse);
        expect(find.byKey(PivaKeys.edit), findsNothing);
        expect(find.byType(InstrumentSegments<PivaTab>), findsNothing);
        // the button stands at the foot of the sheet
        final button = tester.getBottomLeft(find.byKey(PivaKeys.setUp)).dy;
        expect(button, greaterThan(853 - 120));
        expect(find.text(it.pivaProfileSetUp), findsOneWidget);
      },
    );

    testWidgets('the button opens the profile screen, empty', (tester) async {
      await pumpPiva(tester, noProfile: true);

      await tester.tap(find.byKey(PivaKeys.setUp));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<PivaProfileScreen>(find.byType(PivaProfileScreen))
            .existing,
        isNull,
      );
    });

    testWidgets('the same question in English', (tester) async {
      await pumpPiva(tester, noProfile: true, locale: const Locale('en'));

      expect(find.text(en.pivaEmptyTitle), findsOneWidget);
      expect(find.text(en.pivaProfileSetUp), findsOneWidget);
      expect(en.pivaEmptyTitle, isNot(it.pivaEmptyTitle));
    });

    testWidgets('while the data loads the sheet\'s skeleton, never the question', (
      tester,
    ) async {
      // nothing comes from the payments: the screen waits (a skeleton never settles)
      await pumpPiva(
        tester,
        paymentStream: const Stream.empty(),
        settle: false,
      );
      expect(find.byType(SheetSkeleton), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text(it.pivaEmptyTitle), findsNothing);
    });
  });

  group('Compensi, the board', () {
    testWidgets('the figure, the sentence, the legend, the months, the tiles', (
      tester,
    ) async {
      await pumpPiva(tester, view: (_) => boardView());
      await tab(tester, PivaTab.income);

      expect(find.text('Compensi 2026'), findsOneWidget);
      expect(figure(tester), nb('50.100 €'));
      expect(
        find.text('Il 22% in più del 2025, alla stessa data.'),
        findsOneWidget,
      );
      expect(find.text('2026'), findsWidgets);
      final chart = tester.widget<BarsChart>(
        find.byKey(PivaIncomeTab.chartKey),
      );
      expect(chart.values, hasLength(12));
      expect(
        chart.previous,
        hasLength(12),
        reason: 'paired with the year before',
      );
      expect(chart.letters, [
        'G',
        'F',
        'M',
        'A',
        'M',
        'G',
        'L',
        'A',
        'S',
        'O',
        'N',
        'D',
      ]);
      expect(inTile('Media al mese', nb('4.282 €')), findsOneWidget);
      expect(inTile('Incassi', '12'), findsOneWidget);
      expect(inTile('Mese migliore', nb('5.900 €')), findsOneWidget);
    });

    testWidgets('the limit: "mancano 34.900 €", a bar at 59 % and the note', (
      tester,
    ) async {
      await pumpPiva(tester, view: (_) => boardView());
      await tab(tester, PivaTab.income);
      await tester.ensureVisible(find.byKey(PivaIncomeTab.limitKey));
      await tester.pumpAndSettle();

      expect(find.text('Limite del forfettario'), findsOneWidget);
      expect(find.text(nb('mancano 34.900 €')), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.text('85.000'), findsOneWidget);
      expect(
        find.text(
          'Oltre 85.000 esci dal regime dall\'anno dopo, oltre 100.000 subito.',
        ),
        findsOneWidget,
      );
      final ratio =
          tester.getSize(find.byKey(PivaLimit.fillKey)).width /
          tester.getSize(find.byKey(PivaIncomeTab.limitKey)).width;
      expect(ratio, closeTo(50100 / 85000, 0.002));
    });

    testWidgets(
      'past the limit: the excess in the lamp text colour, the bar full',
      (tester) async {
        await pumpPiva(
          tester,
          view: (_) => boardView(total: 90000.5, gross: 90000.5, pct: 5),
        );
        await tab(tester, PivaTab.income);
        await tester.ensureVisible(find.byKey(PivaIncomeTab.limitKey));
        await tester.pumpAndSettle();

        final status = tester.widget<Text>(
          find.text(nb('5.001 € oltre il limite')),
        );
        expect(status.style!.color, StrumentoTokens.light.lampText);
        final ratio =
            tester.getSize(find.byKey(PivaLimit.fillKey)).width /
            tester.getSize(find.byKey(PivaIncomeTab.limitKey)).width;
        expect(ratio, closeTo(1, 0.001));
      },
    );

    testWidgets(
      'a cassa with an integrativo: the receipt of the bank amount, the cents small',
      (tester) async {
        await pumpPiva(
          tester,
          profile: pivaProfile(fundType: 'cassa', integrativeRate: 4),
          view: (_) => boardView(
            total: 48173.08,
            gross: 50100,
            toRemit: 1926.92,
            carved: true,
          ),
        );
        await tab(tester, PivaTab.income);

        expect(figure(tester), nb('48.173,08 €'));
        expect(
          inRow(ReceiptKind.bank, find.text('Incassi in banca')),
          findsOneWidget,
        );
        expect(inRow(ReceiptKind.bank, find.text('50.100,00')), findsOneWidget);
        expect(
          inRow(
            ReceiptKind.integrativo,
            find.text('Contributo integrativo, da versare'),
          ),
          findsOneWidget,
        );
        expect(
          inRow(ReceiptKind.integrativo, find.text('1.926,92')),
          findsOneWidget,
        );
        expect(inRow(ReceiptKind.integrativo, find.text('−')), findsOneWidget);
        expect(
          inRow(ReceiptKind.compensi, find.text('Compensi')),
          findsOneWidget,
        );
        expect(
          inRow(ReceiptKind.compensi, find.text('48.173,08')),
          findsOneWidget,
        );
        expect(inRow(ReceiptKind.compensi, find.text('=')), findsOneWidget);
        await tester.ensureVisible(find.byKey(PivaIncomeTab.limitKey));
        await tester.pumpAndSettle();
        expect(find.text(nb('mancano 36.827 €')), findsOneWidget);
      },
    );

    testWidgets('without that cassa there is no receipt', (tester) async {
      await pumpPiva(tester, view: (_) => boardView());
      await tab(tester, PivaTab.income);

      expect(find.byKey(PivaReceipt.rowKey(ReceiptKind.bank)), findsNothing);
    });

    for (final (pct, line) in <(double?, String)>[
      (8, 'L\'8% in più del 2025, alla stessa data.'),
      (-11, 'L\'11% in meno del 2025, alla stessa data.'),
      (-30, 'Il 30% in meno del 2025, alla stessa data.'),
      (0.2, 'Come il 2025, alla stessa data.'),
      (null, 'Nuovo: nel 2025 non c\'erano incassi.'),
    ]) {
      testWidgets('the sentence for $pct: $line', (tester) async {
        await pumpPiva(tester, view: (_) => boardView(pct: pct));
        await tab(tester, PivaTab.income);

        expect(find.text(line), findsOneWidget);
      });
    }

    testWidgets(
      'a year the ledger does not reach back to says nothing of the year before',
      (tester) async {
        await pumpPiva(tester, view: (_) => boardView(pct: null, noPrev: true));
        await tab(tester, PivaTab.income);

        expect(
          find.textContaining('2025'),
          findsWidgets,
          reason: 'the legend and the ruler',
        );
        expect(find.textContaining('in più'), findsNothing);
        expect(find.textContaining('Nuovo'), findsNothing);
      },
    );

    testWidgets('the English board', (tester) async {
      await pumpPiva(
        tester,
        view: (_) => boardView(),
        locale: const Locale('en'),
      );
      await tab(tester, PivaTab.income);

      expect(find.text('Compensi 2026'), findsOneWidget);
      expect(figure(tester), '€50,100');
      expect(
        find.text('22% more than 2025, at the same date.'),
        findsOneWidget,
      );
      expect(inTile(en.pivaTileAverage, '€4,282'), findsOneWidget);
      await tester.ensureVisible(find.byKey(PivaIncomeTab.limitKey));
      await tester.pumpAndSettle();
      expect(find.text('€34,900 left'), findsOneWidget);
      expect(find.text(en.pivaLimitNote('85,000', '100,000')), findsOneWidget);
    });

    testWidgets('a screen reader reads the chart as one sentence', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpPiva(
        tester,
        view: (_) => boardView(),
        locale: const Locale('en'),
      );
      await tab(tester, PivaTab.income);

      expect(
        find.bySemanticsLabel(
          en.pivaChartSemantics('2026', '€50,100.00', '2025'),
        ),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  group('Compensi, a year with nothing and a declared year', () {
    testWidgets(
      'no income: dashes, one line, where it would show up, and no chart or tiles',
      (tester) async {
        await pumpPiva(tester, view: (_) => boardViewNoData());
        await tab(tester, PivaTab.income);

        expect(find.text(it.pivaNoIncome('2026')), findsOneWidget);
        expect(find.text(it.pivaNoIncomeHint('Freelance')), findsOneWidget);
        expect(find.byType(BarsChart), findsNothing);
        expect(find.byType(StatTile), findsNothing);
        expect(find.byKey(PivaIncomeTab.limitKey), findsNothing);
        expect(figure(tester), nb('––,–– €'));
      },
    );

    testWidgets('a profile with no categories asks for them', (tester) async {
      await pumpPiva(
        tester,
        profile: pivaProfile(categories: const []),
        view: (_) => boardViewNoData(),
      );
      await tab(tester, PivaTab.income);

      expect(find.text(it.pivaNoIncomeNoCategories), findsOneWidget);
    });

    testWidgets(
      'a declared year: said so, "—" for the months, a note for the chart',
      (tester) async {
        await pumpPiva(
          tester,
          profile: pivaProfile(fundType: 'cassa', integrativeRate: 4),
          view: (_) => boardView(
            total: 40000,
            gross: 41600,
            toRemit: 1600,
            carved: true,
            declared: true,
            pct: 3,
          ),
        );
        await tab(tester, PivaTab.income);

        expect(find.text('Compensi 2026 · dichiarato'), findsOneWidget);
        expect(inTile('Media al mese', '—'), findsOneWidget);
        expect(inTile('Mese migliore', '—'), findsOneWidget);
        expect(
          inTile('Incassi', '12'),
          findsOneWidget,
          reason: 'the ledger\'s rows, as the web leaves it',
        );
        expect(
          find.byType(BarsChart),
          findsNothing,
          reason: 'no months to draw',
        );
        expect(
          find.text(
            it.pivaDeclChartNote('2026', nb('41.600,00 €'), nb('40.000,00 €')),
          ),
          findsOneWidget,
        );
        // the reconciliation: the bank row is the declared gross
        expect(inRow(ReceiptKind.bank, find.text('41.600,00')), findsOneWidget);
      },
    );

    testWidgets(
      'the year after a declared one: one series, a note for the other, no delta',
      (tester) async {
        await pumpPiva(
          tester,
          view: (_) =>
              boardView(priorDeclared: true, priorTotal: 40000, pct: null),
        );
        await tab(tester, PivaTab.income);

        final chart = tester.widget<BarsChart>(
          find.byKey(PivaIncomeTab.chartKey),
        );
        expect(chart.previous, isEmpty, reason: 'ink bars alone');
        expect(find.text(it.pivaDeclChartPriorNote('2025')), findsOneWidget);
        expect(
          find.text(it.pivaDeclPrior('2025', nb('40.000,00 €'))),
          findsOneWidget,
        );
        expect(find.textContaining('in più'), findsNothing);
      },
    );

    testWidgets(
      'a year that is not declared keeps its plain label and the year before in the legend',
      (tester) async {
        await pumpPiva(tester, view: (_) => boardView());
        await tab(tester, PivaTab.income);

        expect(find.textContaining('dichiarato'), findsNothing);
        expect(
          find.textContaining(it.pivaDeclChartPriorNote('2025')),
          findsNothing,
        );
      },
    );
  });

  group('the year ruler', () {
    testWidgets(
      'the years from the opening one, the current one chosen; a touch picks another',
      (tester) async {
        await pumpPiva(
          tester,
          profile: pivaProfile(startYear: 2023),
          view: (y) => boardView(year: y),
        );
        await tab(tester, PivaTab.income);

        for (final y in ['2023', '2024', '2025', '2026']) {
          expect(
            find.descendant(
              of: find.byType(MonthRuler),
              matching: find.text(y),
            ),
            findsOneWidget,
          );
        }
        expect(find.byKey(MonthRuler.tickKey(DateTime(2026))), findsOneWidget);
        expect(find.text('Compensi 2026'), findsOneWidget);

        await tester.tap(
          find.descendant(
            of: find.byType(MonthRuler),
            matching: find.text('2025'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Compensi 2025'), findsOneWidget);
        expect(find.byKey(MonthRuler.tickKey(DateTime(2025))), findsOneWidget);
        expect(
          find.text('Il 22% in più del 2024, alla stessa data.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('the ruler of Stima follows the same year', (tester) async {
      await pumpPiva(
        tester,
        profile: pivaProfile(startYear: 2023),
        view: (y) => boardView(year: y),
      );
      await tab(tester, PivaTab.income);
      await tester.tap(
        find.descendant(
          of: find.byType(MonthRuler),
          matching: find.text('2024'),
        ),
      );
      await tester.pumpAndSettle();
      await tab(tester, PivaTab.estimate);

      expect(find.text(it.pivaNetEstimated('2024')), findsOneWidget);
    });

    testWidgets('an opening year in the future leaves only the current year', (
      tester,
    ) async {
      await pumpPiva(
        tester,
        profile: pivaProfile(startYear: 2030),
        view: (y) => boardView(year: y),
      );
      await tab(tester, PivaTab.income);

      expect(
        find.descendant(
          of: find.byType(MonthRuler),
          matching: find.text('2026'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(MonthRuler),
          matching: find.text('2025'),
        ),
        findsNothing,
      );
    });

    testWidgets('an opening year that is last year: two names', (tester) async {
      await pumpPiva(
        tester,
        profile: pivaProfile(startYear: 2025),
        view: (y) => boardView(year: y),
      );
      await tab(tester, PivaTab.income);

      final names = [
        for (final y in ['2023', '2024', '2025', '2026'])
          find
              .descendant(of: find.byType(MonthRuler), matching: find.text(y))
              .evaluate()
              .length,
      ];
      expect(names, [0, 0, 1, 1]);
    });
  });

  group('Stima, the board', () {
    // Gestione Separata: the board's "Contributi, Gestione Separata"
    final gs = pivaProfile(fundType: 'gestione_separata', startYear: 2023);

    testWidgets('the figure with its cents, the sentence, the bar and its key', (
      tester,
    ) async {
      await pumpPiva(tester, profile: gs, view: (_) => boardView());
      await tab(tester, PivaTab.estimate);

      expect(find.text('Netto stimato 2026'), findsOneWidget);
      expect(figure(tester), nb('40.377,26 €'));
      expect(find.text('L\'81% dei compensi resta a te.'), findsOneWidget);
      for (final (name, amount) in [
        ('Ti resta', '40.377,26'),
        ('Contributi, Gestione Separata INPS', '8.750,92'),
        ('Imposta sostitutiva', '971,82'),
      ]) {
        final row = find.ancestor(
          of: find.text(name),
          matching: find.byType(MergeSemantics),
        );
        expect(
          find.descendant(of: row.first, matching: find.text(amount)),
          findsOneWidget,
          reason: name,
        );
      }
      // the parts are shares of the compensi: 80.6 %, 17.5 %, 1.9 %
      final w = [
        for (var i = 0; i < 3; i++)
          tester.getSize(find.byKey(PivaStack.partKey(i))).width,
      ];
      final all = w.fold<double>(0, (a, b) => a + b) + 4; // the two 2 px gaps
      expect(w[0] / all, closeTo(40377.26 / 50100, 0.01));
      expect(w[1] / all, closeTo(8750.92 / 50100, 0.01));
      expect(w[2] / all, closeTo(971.82 / 50100, 0.01));
      // and they are seen: a child-less box in a Row would have no height at all
      for (var i = 0; i < 3; i++) {
        expect(
          tester.getSize(find.byKey(PivaStack.partKey(i))).height,
          14,
          reason: 'part $i',
        );
      }
    });

    testWidgets(
      'the tax, step by step: five lines, the total heavier, the footnote',
      (tester) async {
        await pumpPiva(tester, profile: gs, view: (_) => boardView());
        await tab(tester, PivaTab.estimate);

        expect(find.text('L\'imposta, passo per passo'), findsOneWidget);
        for (final (kind, label, amount, sign) in [
          (ReceiptKind.compensi, 'Compensi', '50.100,00', ''),
          (ReceiptKind.gross, '67%, reddito lordo', '33.567,00', '×'),
          (
            ReceiptKind.contributions,
            'Contributi versati nel 2026',
            '14.130,57',
            '−',
          ),
          (ReceiptKind.taxable, 'Imponibile', '19.436,43', '='),
          (ReceiptKind.tax, '5%, imposta', '971,82', '×'),
        ]) {
          expect(inRow(kind, find.text(label)), findsOneWidget, reason: label);
          expect(inRow(kind, find.text(amount)), findsOneWidget, reason: label);
          if (sign.isNotEmpty) {
            expect(inRow(kind, find.text(sign)), findsOneWidget, reason: label);
          }
        }
        final total = tester.widget<Text>(
          inRow(ReceiptKind.taxable, find.text('Imponibile')),
        );
        expect(total.style!.fontWeight, FontWeight.w700);
        expect(
          find.text(
            'Stima dalle entrate del registro. Le cifre della commercialista la sostituiscono.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('a net that is a whole number has no cents', (tester) async {
      final e = PivaYear(
        year: 2026,
        revenue: 10000,
        grossIncome: 6700,
        contributionsPaid: 0,
        taxable: 6700,
        tax: 1005,
        contributions: 1995,
        net: 7000,
      );
      await pumpPiva(
        tester,
        profile: gs,
        view: (_) => boardView(total: 10000, estimate: e),
      );
      await tab(tester, PivaTab.estimate);

      expect(figure(tester), nb('7.000 €'));
    });

    testWidgets(
      'a net below nothing: the minus first, the bar all contributions, no sentence',
      (tester) async {
        final e = PivaYear(
          year: 2026,
          revenue: 1000,
          grossIncome: 670,
          contributionsPaid: 0,
          taxable: 670,
          tax: 0,
          contributions: 3000,
          net: -2000,
        );
        await pumpPiva(
          tester,
          profile: gs,
          view: (_) => boardView(total: 1000, estimate: e),
        );
        await tab(tester, PivaTab.estimate);

        expect(figure(tester), nb('−2.000 €'));
        expect(
          find.byKey(PivaStack.partKey(0)),
          findsNothing,
          reason: 'nothing stays',
        );
        expect(find.byKey(PivaStack.partKey(1)), findsOneWidget);
        expect(
          find.textContaining('resta a te'),
          findsOneWidget,
          reason: '0 % stays: "Il 0%"',
        );
      },
    );

    testWidgets('no compensi at all: no bar, no sentence', (tester) async {
      final e = PivaYear(
        year: 2026,
        revenue: 0,
        grossIncome: 0,
        contributionsPaid: 0,
        taxable: 0,
        tax: 0,
        contributions: 0,
        net: 0,
      );
      await pumpPiva(
        tester,
        profile: gs,
        view: (_) => boardView(total: 0, estimate: e),
      );
      await tab(tester, PivaTab.estimate);

      expect(find.byKey(PivaStack.partKey(0)), findsNothing);
      expect(find.textContaining('resta a te'), findsNothing);
      expect(figure(tester), nb('0 €'));
    });

    testWidgets(
      'a declared year: "dichiarato" on the first line and its own footnote',
      (tester) async {
        await pumpPiva(
          tester,
          profile: gs,
          view: (_) => boardView(declared: true),
        );
        await tab(tester, PivaTab.estimate);

        expect(
          inRow(ReceiptKind.compensi, find.text('Compensi · dichiarato')),
          findsOneWidget,
        );
        expect(find.text(it.pivaDeclEstimateFoot('2026')), findsOneWidget);
        expect(find.text(it.pivaEstimateFoot), findsNothing);
      },
    );

    testWidgets('the English board', (tester) async {
      await pumpPiva(
        tester,
        profile: gs,
        view: (_) => boardView(),
        locale: const Locale('en'),
      );
      await tab(tester, PivaTab.estimate);

      expect(find.text('Estimated net 2026'), findsOneWidget);
      expect(figure(tester), '€40,377.26');
      expect(find.text('81% of your compensi stays with you.'), findsOneWidget);
      expect(find.text('The tax, step by step'), findsOneWidget);
      expect(find.text('You keep'), findsOneWidget);
    });

    testWidgets(
      'a fund the table does not know has no name after "Contributi"',
      (tester) async {
        await pumpPiva(
          tester,
          profile: pivaProfile(fundType: 'altro'),
          view: (_) => boardView(),
        );
        await tab(tester, PivaTab.estimate);

        expect(find.text(pivaContributions), findsOneWidget);
      },
    );
  });

  group('Stima, the real derivation, to the cent', () {
    // All the income is in the current year, so the deductible contributions are 0
    // (they come from the year before) and the figures are derived by hand: 10,000
    // of compensi at coefficient 67 → gross 6,700 → tax 15 % = 1,005.00, Gestione
    // Separata 26.07 % = 1,746.69 → net 7,248.31.
    final gs = pivaProfile(fundType: 'gestione_separata', startYear: year - 1);

    testWidgets(
      '10.000 of compensi: gross 6.700, tax 1.005,00, contributions 1.746,69, net 7.248,31',
      (tester) async {
        await pumpPiva(
          tester,
          profile: gs,
          txns: [pivaInvoice(10000, DateTime(year, 6, 15, 12))],
          year: year,
        );
        await tab(tester, PivaTab.estimate);

        expect(figure(tester), nb('7.248,31 €'));
        expect(inRow(ReceiptKind.gross, find.text('6.700,00')), findsOneWidget);
        expect(
          inRow(ReceiptKind.taxable, find.text('6.700,00')),
          findsOneWidget,
        );
        expect(
          inRow(ReceiptKind.tax, find.text('15%, imposta')),
          findsOneWidget,
        );
        expect(inRow(ReceiptKind.tax, find.text('1.005,00')), findsOneWidget);
        expect(
          find.text('1.746,69'),
          findsOneWidget,
          reason: 'the contributions, in the key of the bar',
        );
      },
    );

    testWidgets(
      'and Compensi reads the same ledger: the figure, the best month, one payment',
      (tester) async {
        await pumpPiva(
          tester,
          profile: gs,
          txns: [pivaInvoice(10000, DateTime(year, 6, 15, 12))],
          year: year,
        );
        await tab(tester, PivaTab.income);

        expect(figure(tester), nb('10.000 €'));
        expect(inTile('Mese migliore', nb('10.000 €')), findsOneWidget);
        expect(inTile('Incassi', '1'), findsOneWidget);
        expect(
          tester
              .widget<BarsChart>(find.byKey(PivaIncomeTab.chartKey))
              .values[5],
          10000,
        );
      },
    );
  });

  group('the acconti already paid', () {
    // Opened in 2024, 2025 declared, a ledger from 2026: nobody knows what was paid
    // for 2025, and the saldo would come out whole.
    final p = pivaProfile(
      fundType: 'gestione_separata',
      startYear: 2024,
      declaredIncome: {'2025': 60000.0},
    );

    Future<PivaFinance> ask(
      WidgetTester tester, {
      List<PivaPaymentData> payments = const [],
    }) async {
      final finance = PivaFinance();
      await pumpPiva(
        tester,
        profile: p,
        payments: payments,
        ledgerStart: DateTime(2026, 1, 1, 12),
        finance: finance,
        view: (y) => boardView(year: y),
      );
      await tab(tester, PivaTab.estimate);
      return finance;
    }

    testWidgets('one figure becomes the two acconti, already paid', (
      tester,
    ) async {
      final finance = await ask(tester);
      await tester.tap(find.widgetWithText(BarButton, it.pivaAdvWrite));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(PivaEntryKeys.field), '2.175,00');
      await tester.tap(find.byKey(PivaEntryKeys.done));
      await tester.pumpAndSettle();

      expect(
        [for (final s in finance.payments) (s.key, s.amount, s.paidDate)],
        [
          ('2025:imposta_acconto1', 1087.5, DateTime(2025, 6, 30)),
          ('2025:imposta_acconto2', 1087.5, DateTime(2025, 12, 1)),
        ],
      );
    });

    testWidgets('"Nessun acconto" is an answer too', (tester) async {
      final finance = await ask(tester);
      await tester.tap(find.widgetWithText(BarButton, it.pivaAdvNone));
      await tester.pumpAndSettle();

      expect([for (final s in finance.payments) s.amount], [0, 0]);
    });

    testWidgets('answered: the ruler, no card', (tester) async {
      await ask(
        tester,
        payments: [
          pivaPayment(
            'a1',
            key: '2025:imposta_acconto1',
            kind: 'imposta',
            due: DateTime(2025, 6, 30),
            amount: 0,
            paid: DateTime(2025, 6, 30),
          ),
        ],
      );
      expect(find.text(it.pivaDeclBannerLabel), findsNothing);
      expect(find.byType(MonthRuler), findsOneWidget);
    });
  });

  group('the missing year', () {
    // The ledger starts on 1 March 2025: 2025 is not covered, so the saldo and the
    // acconti of 2026 rest on a figure nobody gave. The board's 35.100 is what the
    // ledger holds for it.
    final p = pivaProfile(fundType: 'gestione_separata', startYear: 2024);
    final starts = DateTime(2025, 3, 1, 12);
    final held = [pivaInvoice(35100, DateTime(2025, 6, 15, 12))];

    Finder write() =>
        find.widgetWithText(BarButton, 'Scrivi i compensi del 2025');
    Finder useLedger() =>
        find.widgetWithText(BarButton, nb('Usa il registro, 35.100 €'));
    bool enabled(WidgetTester tester, Finder f) =>
        tester.widget<BarButton>(f).onPressed != null;

    Future<void> pumpMissing(
      WidgetTester tester, {
      PivaProfileData? profile,
      PivaFinance? finance,
      Stream<DateTime?>? ledger,
      DateTime? start,
      Locale locale = const Locale('it'),
    }) async {
      await pumpPiva(
        tester,
        profile: profile ?? p,
        txns: held,
        ledgerStart: start ?? starts,
        ledger: ledger,
        finance: finance,
        locale: locale,
        view: (y) => boardView(year: y),
      );
      await tab(tester, PivaTab.estimate);
    }

    testWidgets(
      'the card asks, in the words of the board, where the ruler would be',
      (tester) async {
        await pumpMissing(tester);

        expect(find.text('Manca un dato'), findsOneWidget);
        expect(
          find.text('Il registro non\ncopre tutto il 2025'),
          findsOneWidget,
        );
        expect(
          find.text(
            'Comincia il 1° marzo 2025. Il saldo 2025 e gli acconti 2026 si basano sui compensi di quell\'anno.',
          ),
          findsOneWidget,
        );
        expect(write(), findsOneWidget);
        expect(useLedger(), findsOneWidget);
        expect(
          find.byType(MonthRuler),
          findsNothing,
          reason: 'the card takes its place',
        );
        // the lamp of the card is lit
        final lamp = tester.widget<Lamp>(
          find.descendant(
            of: find.byType(InstrumentNotice),
            matching: find.byType(Lamp),
          ),
        );
        expect(lamp.on, isTrue);
      },
    );

    testWidgets('the estimate under it is provisional, and drawn grey', (
      tester,
    ) async {
      await pumpMissing(tester);

      expect(find.text('Netto stimato 2026, provvisorio'), findsOneWidget);
      final figureText = tester.widget<Text>(
        find.byKey(StatsReading.figureKey),
      );
      expect(figureText.textSpan!.style!.color, StrumentoTokens.light.soft);
      final part = tester.widget<DecoratedBox>(
        find.byKey(PivaStack.partKey(0)),
      );
      expect(
        (part.decoration as BoxDecoration).color,
        isNot(StrumentoTokens.light.ink),
      );
    });

    testWidgets('only Stima shows it: Scadenze and Compensi are as without', (
      tester,
    ) async {
      await pumpMissing(tester);

      await tab(tester, PivaTab.income);
      expect(find.text('Manca un dato'), findsNothing);
      expect(find.byType(MonthRuler), findsOneWidget);
      await tab(tester, PivaTab.deadlines);
      expect(find.text('Manca un dato'), findsNothing);
    });

    testWidgets('an empty ledger asks as well, in its own words', (
      tester,
    ) async {
      await pumpPiva(
        tester,
        profile: p,
        ledger: Stream.value(null),
        view: (y) => boardView(year: y),
      );
      await tab(tester, PivaTab.estimate);

      expect(
        find.text(
          'Non ha ancora movimenti. Il saldo 2025 e gli acconti 2026 si basano sui compensi di quell\'anno.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('in English the card speaks English', (tester) async {
      await pumpMissing(tester, locale: const Locale('en'));

      expect(find.text(en.pivaDeclBannerLabel), findsOneWidget);
      expect(
        find.text("The ledger doesn't\ncover all of 2025"),
        findsOneWidget,
      );
      expect(find.text(en.pivaDeclWrite('2025')), findsOneWidget);
      expect(find.text(en.pivaDeclUseLedger('€35,100')), findsOneWidget);
      expect(find.text('Estimated net 2026, provisional'), findsOneWidget);
    });

    group('where it does not ask', () {
      testWidgets('a ledger that reaches back to last year', (tester) async {
        await pumpMissing(
          tester,
          // opened in 2025: no acconti of that year to ask about either
          profile: pivaProfile(fundType: 'gestione_separata', startYear: 2025),
          start: DateTime(2025, 1, 1, 12),
        );
        expect(find.text('Manca un dato'), findsNothing);
        expect(find.byType(MonthRuler), findsOneWidget);
      });

      testWidgets('a partita IVA opened this year', (tester) async {
        await pumpMissing(
          tester,
          profile: pivaProfile(fundType: 'gestione_separata', startYear: 2026),
        );
        expect(find.text('Manca un dato'), findsNothing);
      });

      for (final declared in <Map<String, double?>>[
        {'2025': 30000.0},
        {'2025': null},
      ]) {
        testWidgets('last year already answered ($declared)', (tester) async {
          await pumpMissing(
            tester,
            profile: pivaProfile(
              fundType: 'gestione_separata',
              startYear: 2025,
              declaredIncome: declared,
            ),
          );
          expect(find.text('Manca un dato'), findsNothing);
          expect(find.text('Netto stimato 2026'), findsOneWidget);
        });
      }

      testWidgets('not until the ledger has answered, then it shows', (
        tester,
      ) async {
        final ledger = StreamController<DateTime?>();
        addTearDown(ledger.close);
        await pumpMissing(tester, ledger: ledger.stream);

        expect(find.text('Manca un dato'), findsNothing);
        expect(
          find.text('Netto stimato 2026'),
          findsOneWidget,
          reason: 'the screen itself is up',
        );

        ledger.add(starts);
        await tester.pump();
        await tester.pumpAndSettle();

        expect(find.text('Manca un dato'), findsOneWidget);
      });

      testWidgets(
        'another year than the one that rests on it: the ruler, no card',
        (tester) async {
          await pumpPiva(
            tester,
            profile: p,
            ledgerStart: starts,
            year: 2025,
            view: (y) => boardView(year: y),
          );
          await tab(tester, PivaTab.estimate);

          expect(find.text('Manca un dato'), findsNothing);
          expect(find.byType(MonthRuler), findsOneWidget);
          expect(find.text('Netto stimato 2025'), findsOneWidget);
        },
      );
    });

    testWidgets(
      '"Scrivi i compensi" opens the "L\'anno prima" entry for the missing year, over the profile shown',
      (tester) async {
        await pumpMissing(tester);

        await tester.tap(write());
        await tester.pumpAndSettle();

        final entry = tester.widget<PivaDeclaredScreen>(
          find.byType(PivaDeclaredScreen),
        );
        expect(entry.year, 2025);
        expect(entry.writeTo, same(p));
        expect(entry.initial, isEmpty, reason: 'the year was never answered');
        expect(find.byType(PivaProfileScreen), findsNothing);
      },
    );

    testWidgets(
      '"Usa il registro" saves once, with the whole map and every other field as it was',
      (tester) async {
        final full = pivaProfile(
          fundType: 'cassa',
          integrativeRate: 4,
          startYear: 2022,
          declaredIncome: {'2023': 999.0},
        );
        final finance = PivaFinance();
        // a cassa at 4 %: 35.100 banked is 33.750 of compensi, which the button says
        await pumpMissing(tester, profile: full, finance: finance);
        expect(find.text(nb('Usa il registro, 33.750 €')), findsOneWidget);

        await tester.tap(find.text(nb('Usa il registro, 33.750 €')));
        await tester.pump();
        await tester.pump();

        expect(finance.profiles, hasLength(1));
        final got = finance.profiles.single;
        // Not `{2025: null}` alone: a write replaces the whole object on the server.
        expect(got.declaredIncome, {'2023': 999.0, '2025': null});
        expect(
          got.declaredIncome.containsKey('2025'),
          isTrue,
          reason: 'null is an answer',
        );
        expect(got.atecoCode, full.atecoCode);
        expect(got.coefficient, full.coefficient);
        expect(got.startYear, full.startYear);
        expect(got.startupRate, full.startupRate);
        expect(got.fundType, full.fundType);
        expect(got.fundName, full.fundName);
        expect(got.subjectiveRate, full.subjectiveRate);
        expect(got.integrativeRate, full.integrativeRate);
        expect(got.minSubjective, full.minSubjective);
        expect(got.minIntegrative, full.minIntegrative);
        expect(got.inpsReduction, full.inpsReduction);
        expect(got.incomeCategories, full.incomeCategories);
      },
    );

    testWidgets(
      'while the write is in flight both buttons wait, and a second tap writes nothing',
      (tester) async {
        final gate = Completer<void>();
        final finance = PivaFinance(gate: gate);
        await pumpMissing(tester, finance: finance);

        await tester.tap(useLedger());
        await tester.pump();

        expect(enabled(tester, write()), isFalse);
        expect(enabled(tester, useLedger()), isFalse);
        await tester.tap(useLedger(), warnIfMissed: false);
        await tester.pump();
        expect(finance.profiles, hasLength(1));

        // The recorder writes nothing, so the profile does not change and the card
        // stays: the buttons must come back.
        gate.complete();
        await tester.pump();
        await tester.pump();

        expect(enabled(tester, write()), isTrue);
        expect(enabled(tester, useLedger()), isTrue);
        expect(find.text('Manca un dato'), findsOneWidget);
      },
    );

    testWidgets(
      'a failing save says so in a toast, and the card stays with its buttons on',
      (tester) async {
        final finance = PivaFinance(fail: true);
        await pumpMissing(tester, finance: finance);

        await tester.tap(useLedger());
        await tester.pump();
        await tester.pump();

        expect(find.byType(SnackBar), findsOneWidget);
        expect(
          find.text(it.pivaProfileSaveError(it.errUnexpected)),
          findsOneWidget,
        );
        expect(find.textContaining('disk full'), findsNothing);
        expect(finance.profiles, hasLength(1));
        expect(find.text('Manca un dato'), findsOneWidget);
        expect(enabled(tester, write()), isTrue);
        expect(enabled(tester, useLedger()), isTrue);
      },
    );

    testWidgets(
      'a screen reader reads the title as a heading, and the buttons are 56 dp',
      (tester) async {
        final handle = tester.ensureSemantics();
        await pumpMissing(tester);

        expect(
          tester.getSemantics(
            find.text('Il registro non\ncopre tutto il 2025'),
          ),
          containsSemantics(
            isHeader: true,
            label: 'Il registro non\ncopre tutto il 2025',
          ),
        );
        for (final b in [write(), useLedger()]) {
          expect(tester.getSize(b).height, greaterThanOrEqualTo(56));
        }
        handle.dispose();
      },
    );
  });

  test('pivaNumber prints the shortest form', () {
    expect(pivaNumber(67.0), '67');
    expect(pivaNumber(5.000000000000001), '5');
    Intl.defaultLocale = 'it';
    addTearDown(() => Intl.defaultLocale = null);
    expect(pivaNumber(26.07), '26,07');
  });

  test('a figure: the cents only when there are some, the minus apart', () {
    final c = NumberFormat.simpleCurrency(name: 'EUR', locale: 'it_IT');
    expect(pivaFigure(c, 50100), (sign: '', whole: '50.100', cents: null));
    expect(pivaFigure(c, 48173.08), (sign: '', whole: '48.173', cents: ',08'));
    expect(pivaFigure(c, -2000.5), (sign: '−', whole: '2.000', cents: ',50'));
    expect(pivaFigure(c, 0), (sign: '', whole: '0', cents: null));
    expect(
      pivaFigure(
        NumberFormat.simpleCurrency(name: 'EUR', locale: 'en_US'),
        1234.5,
      ),
      (sign: '', whole: '1,234', cents: '.50'),
    );
  });

  test(
    'pivaNoBreak glues each dot to the word before it and changes nothing else',
    () {
      expect(
        pivaNoBreak('Imposta sostitutiva · Saldo ministeriale'),
        'Imposta sostitutiva\u00A0· Saldo ministeriale',
      );
      expect(pivaNoBreak('Bollo'), 'Bollo');
    },
  );

  test('pivaNoBreak keeps a closing year with the word it belongs to', () {
    expect(
      pivaNoBreak('Imposta sostitutiva · Saldo 2025'),
      'Imposta sostitutiva\u00A0· Saldo\u00A02025',
    );
    expect(pivaNoBreak('Bollo 2025'), 'Bollo\u00A02025');
    // only a year, only at the end
    expect(pivaNoBreak('Acconto 1500'), 'Acconto 1500');
    expect(pivaNoBreak('2025 Bollo'), '2025 Bollo');
  });

  test('pivaDay: the first of an Italian month is "1°", English is not', () {
    expect(pivaDay(DateTime(2025, 3, 1), 'it', year: true), '1° marzo 2025');
    expect(pivaDay(DateTime(2026, 12, 16), 'it'), '16 dicembre');
    expect(pivaDay(DateTime(2026, 12, 1), 'it'), '1° dicembre');
    expect(pivaDay(DateTime(2025, 3, 1), 'en', year: true), 'March 1, 2025');
    expect(
      pivaWeekdayDay(DateTime(2026, 12, 16), 'it'),
      'Mercoledì 16 dicembre',
    );
  });
}

/// A view with nothing in it, for the year and the one before.
PivaYearView boardViewNoData() => PivaYearView(
  year: 2026,
  months: List.filled(12, 0.0),
  priorMonths: List.filled(12, 0.0),
  total: 0,
  prior: 0,
  pct: 0,
  concludedMonths: 11,
  average: 0,
  count: 0,
  best: 0,
  bestMonth: 0,
  currentMonth: 11,
  hasData: false,
  carved: false,
  gross: 0,
  toRemit: 0,
  estimate: PivaYear(
    year: 2026,
    revenue: 0,
    grossIncome: 0,
    contributionsPaid: 0,
    taxable: 0,
    tax: 0,
    contributions: 0,
    net: 0,
  ),
  ratePct: 5,
  declared: false,
  priorDeclared: false,
  noPrev: false,
);
