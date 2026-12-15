import 'package:budgetti/core/home_rules.dart' show deadlineLit;
import 'package:budgetti/core/piva_rules.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/instrument/segments.dart';
import 'package:budgetti/core/widgets/instrument/switch.dart';
import 'package:budgetti/features/piva/piva_deadline_screen.dart';
import 'package:budgetti/features/piva/piva_deadlines_screen.dart';
import 'package:budgetti/features/piva/piva_deadlines_tab.dart';
import 'package:budgetti/features/piva/piva_format.dart';
import 'package:budgetti/features/piva/piva_parts.dart';
import 'package:budgetti/features/piva/piva_screen.dart' show PivaTab;
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/l10n/app_localizations_it.dart';
import 'package:budgetti/models/piva.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'fixtures/load_geist.dart';
import 'fixtures/piva_pump.dart';

/// The Scadenze tab of Partita IVA, state by state of its board
/// (`PartitaIVA.png`), through what it says and what a touch does. Today is
/// Monday 14 December 2026, the day of the board. The calendar is the engine's
/// over a made-up artigiani profile with no income (its twelve fixed quarterly
/// rates), plus the accountant's saved rows: every figure that is not
/// a literal of the board is read back from the engine, never written by hand.
/// The rules themselves are in piva_rules_test.dart.
void main() {
  setUpAll(loadGeist);

  final it = AppLocalizationsIt();
  final en = AppLocalizationsEn();

  // The official amount of the board: INPS, 1.240 €, Wednesday 16 December.
  final inps = pivaPayment(
    'inps',
    kind: 'contributi',
    label: 'INPS',
    due: DateTime(2026, 12, 16),
    amount: 1240,
    note: 'Dal commercialista',
  );
  final overdue = pivaPayment(
    'over',
    kind: 'imposta',
    label: 'Cartella',
    due: DateTime(2026, 11, 20),
    amount: 700,
  );

  List<PivaDeadline> calendar(
    List<PivaPaymentData> payments, [
    PivaProfileData? p,
  ]) => deadlines(p ?? pivaProfile(), const [], payments, pivaToday);

  Finder display() => find.byKey(InstrumentDisplay.faceKey);
  bool lit(WidgetTester tester) => tester
      .widget<Lamp>(find.descendant(of: display(), matching: find.byType(Lamp)))
      .on;
  // The tile named [label]: its three lines.
  Finder tile(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byType(PivaFigureTile),
  );
  Finder inTile(String label, String text) =>
      find.descendant(of: tile(label), matching: find.text(text));

  group('the next deadline, on the display', () {
    testWidgets(
      'an official one within the week: the figure, the title, the day and the lamp lit',
      (tester) async {
        await pumpPiva(tester, payments: [inps]);

        expect(find.text(it.pivaDlNext), findsOneWidget);
        expect(
          find.descendant(of: display(), matching: find.text('1.240,00')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: display(), matching: find.text('€')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: display(), matching: find.text('INPS')),
          findsOneWidget,
        );
        expect(
          find.text('Mercoledì 16 dicembre, fra 2 giorni.'),
          findsOneWidget,
        );
        expect(lit(tester), isTrue);
      },
    );

    testWidgets('an estimate: the lamp stays out, however near it is', (
      tester,
    ) async {
      // No saved row at all: the next deadline is an estimate of the calendar.
      await pumpPiva(tester);
      final next = nextPivaDeadline(calendar(const []), pivaToday)!;
      expect(next.estimated, isTrue);

      expect(
        find.descendant(
          of: display(),
          matching: find.text(plainMoneyIt(next.amount)),
        ),
        findsOneWidget,
      );
      expect(lit(tester), isFalse);
      // the lamp rule is the Home's: one function for both
      expect(deadlineLit(next, pivaToday), isFalse);
    });

    testWidgets(
      'an official one past its day lights the lamp, though the next deadline is an estimate',
      (tester) async {
        await pumpPiva(tester, payments: [overdue]);
        final next = nextPivaDeadline(calendar([overdue]), pivaToday)!;
        expect(next.estimated, isTrue);
        expect(deadlineLit(next, pivaToday), isFalse);

        expect(lit(tester), isTrue);
      },
    );

    testWidgets(
      'a deadline of 0 € past its day is not late: the tile and the lamp stay quiet',
      (tester) async {
        final nothing = pivaPayment(
          'zero',
          kind: 'imposta',
          label: 'Acconto non dovuto',
          due: DateTime(2026, 11, 20),
          amount: 0,
        );
        await pumpPiva(tester, payments: [nothing]);

        final value = tester.widget<Text>(
          inTile(it.pivaDlOverdue, nb('0 €')),
        );
        expect(value.style!.color, StrumentoTokens.light.ink);
        expect(lit(tester), isFalse);
      },
    );

    testWidgets(
      'today and tomorrow are said in words, and the English board reads the same',
      (tester) async {
        await pumpPiva(
          tester,
          payments: [inps],
          now: DateTime(2026, 12, 16, 9),
          locale: const Locale('en'),
        );
        expect(find.text('Wednesday, December 16, today.'), findsOneWidget);
        expect(find.text(en.pivaDlNext), findsOneWidget);
        expect(find.text(en.pivaDlMarkPaid), findsOneWidget);
      },
    );

    testWidgets(
      'the ruler of the month: today a dark tick, the deadline the lamp orange, with its day',
      (tester) async {
        await pumpPiva(tester, payments: [inps]);
        final t = StrumentoTokens.light;

        Color colour(int day) => tester
            .widget<ColoredBox>(find.byKey(PivaDayRuler.tickKey(day)))
            .color;
        expect(find.byKey(PivaDayRuler.tickKey(31)), findsOneWidget);
        expect(
          find.byKey(PivaDayRuler.tickKey(32)),
          findsNothing,
          reason: 'December has 31 days',
        );
        expect(colour(14), t.ink);
        expect(colour(16), t.lamp);
        expect(colour(10), t.ink, reason: 'the days up to today are dark');
        expect(colour(20), isNot(t.ink));
        expect(find.text(it.pivaRulerToday), findsOneWidget);
        expect(find.text('16'), findsOneWidget);
      },
    );
  });

  testWidgets(
    'the deadline tick is orange only when the lamp says so: an estimate is ink',
    (tester) async {
      await pumpPiva(tester);
      final next = nextPivaDeadline(calendar(const []), pivaToday)!;
      final t = StrumentoTokens.light;

      final tick = tester.widget<ColoredBox>(
        find.byKey(PivaDayRuler.tickKey(next.dueDate!.day)),
      );
      expect(tick.color, t.ink);
    },
  );

  group('Segna pagata', () {
    testWidgets(
      'an official one writes at once, paid today, and the toast takes it back',
      (tester) async {
        final finance = PivaFinance();
        await pumpPiva(tester, payments: [inps], finance: finance);

        await tester.tap(find.byKey(PivaDeadlinesKeys.markPaid));
        await tester.pumpAndSettle();

        final s = finance.payments.single;
        expect(s.id, 'inps');
        expect(s.kind, 'contributi');
        expect(s.label, 'INPS');
        expect(s.dueDate, DateTime(2026, 12, 16));
        expect(s.amount, 1240);
        expect(s.paidDate, pivaToday);
        expect(s.note, 'Dal commercialista');
        expect(find.byType(PivaDeadlineScreen), findsNothing);
        expect(find.text(it.pivaDlMarkedPaid), findsOneWidget);

        await tester.tap(find.text(it.detUndo));
        await tester.pumpAndSettle();
        expect(finance.payments, hasLength(2));
        expect(finance.payments.last.id, 'inps');
        expect(finance.payments.last.paidDate, isNull);
        expect(finance.payments.last.amount, 1240);
      },
    );

    testWidgets(
      'an estimate opens the screen on its amount with "Pagata" on, and writes nothing',
      (tester) async {
        final finance = PivaFinance();
        await pumpPiva(tester, finance: finance);
        final next = nextPivaDeadline(calendar(const []), pivaToday)!;

        await tester.tap(find.byKey(PivaDeadlinesKeys.markPaid));
        await tester.pumpAndSettle();

        final open = tester.widget<PivaDeadlineScreen>(
          find.byType(PivaDeadlineScreen),
        );
        expect(open.markPaid, isTrue);
        expect(open.deadline!.key, next.key);
        expect(
          open.canRevert,
          isFalse,
          reason: 'an estimate has no saved row to take back',
        );
        expect(open.now, pivaToday);
        expect(
          tester
              .widget<InstrumentSwitch>(
                find.descendant(
                  of: find.byKey(PivaDeadlineKeys.paid),
                  matching: find.byType(InstrumentSwitch),
                ),
              )
              .value,
          isTrue,
        );
        expect(finance.payments, isEmpty);
      },
    );

    testWidgets('a failing write says so in a toast, never the exception', (
      tester,
    ) async {
      final finance = PivaFinance(fail: true);
      await pumpPiva(tester, payments: [inps], finance: finance);

      await tester.tap(find.byKey(PivaDeadlinesKeys.markPaid));
      await tester.pumpAndSettle();

      expect(finance.payments, hasLength(1));
      expect(find.text(it.pivaDlSaveError(it.errUnexpected)), findsOneWidget);
      expect(find.textContaining('disk full'), findsNothing);
      expect(find.text(it.pivaDlMarkedPaid), findsNothing);
      expect(find.byKey(PivaDeadlinesKeys.markPaid), findsOneWidget);
    });
  });

  group('the three tiles', () {
    testWidgets(
      'the board: the month of the next deadline, nothing late, the past estimates',
      (tester) async {
        await pumpPiva(tester, payments: [inps]);
        final totals = deadlineTotals(calendar([inps]), pivaToday);
        expect(totals.overdue, 0);
        expect(totals.count.unrecorded, greaterThan(0));

        expect(inTile('Entro dicembre', nb('1.240 €')), findsOneWidget);
        expect(inTile('Entro dicembre', '1 scadenza'), findsOneWidget);
        expect(inTile(it.pivaDlOverdue, nb('0 €')), findsOneWidget);
        expect(inTile(it.pivaDlOverdue, it.pivaDlNone), findsOneWidget);
        expect(
          inTile(
            it.pivaDlNotRecorded,
            nb(
              NumberFormat.currency(
                locale: 'it_IT',
                symbol: '€',
                decimalDigits: 0,
              ).format(totals.unrecorded),
            ),
          ),
          findsOneWidget,
        );
        expect(
          inTile(
            it.pivaDlNotRecorded,
            it.pivaDlPastCount(totals.count.unrecorded),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'an official one past its day: "In ritardo" in the lamp text colour, with its amount',
      (tester) async {
        await pumpPiva(tester, payments: [inps, overdue]);

        expect(inTile(it.pivaDlOverdue, nb('700 €')), findsOneWidget);
        expect(inTile(it.pivaDlOverdue, '1 scadenza'), findsOneWidget);
        final value = tester.widget<Text>(
          inTile(it.pivaDlOverdue, nb('700 €')),
        );
        expect(value.style!.color, StrumentoTokens.light.lampText);
        // an estimate past its day is never that colour
        final unrecorded = tester.widget<Text>(
          find
              .descendant(
                of: tile(it.pivaDlNotRecorded),
                matching: find.byType(Text),
              )
              .at(1),
        );
        expect(unrecorded.style!.color, StrumentoTokens.light.ink);
      },
    );

    testWidgets(
      'a quiet month: the next deadline is in another month, the first tile follows it',
      (tester) async {
        // No saved row: the next one is an estimate of 2027.
        await pumpPiva(tester);
        final next = nextPivaDeadline(calendar(const []), pivaToday)!;
        final month = DateFormat('MMM y', 'it').format(next.dueDate!);
        expect(next.dueDate!.year, isNot(pivaToday.year));

        // another year: the year is said, or "Entro giugno" could be this June;
        // the month short, or the label shrinks to fit the tile
        expect(find.text('Entro $month'), findsOneWidget);
        expect(find.text('Entro dicembre'), findsNothing);
      },
    );
  });

  group('"Poi": what follows, by day', () {
    testWidgets(
      'a section a year, a row a day: hollow dot for an estimate, how many it sums',
      (tester) async {
        await pumpPiva(tester, payments: [inps]);
        final groups = thenGroups(calendar([inps]), pivaToday);
        expect(groups, isNotEmpty);

        for (final g in groups) {
          expect(find.text('Poi, nel ${g.year}'), findsOneWidget);
          for (final d in g.days) {
            final row = find.byKey(PivaDeadlinesKeys.group(d.day));
            await tester.ensureVisible(row);
            expect(
              find.descendant(
                of: row,
                matching: find.text(pivaDay(d.day, 'it')),
              ),
              findsOneWidget,
            );
            expect(
              find.descendant(
                of: row,
                matching: find.text(
                  '${it.pivaItems(d.count)}, ${d.official ? 'ufficiale' : 'stima'}',
                ),
              ),
              findsOneWidget,
            );
            expect(
              find.descendant(
                of: row,
                matching: find.text(plainMoneyIt(d.sum)),
              ),
              findsOneWidget,
            );
            final sign = tester.widget<PivaSignMark>(
              find.descendant(of: row, matching: find.byType(PivaSignMark)),
            );
            expect(
              sign.sign,
              d.official ? DeadlineSign.official : DeadlineSign.estimate,
            );
          }
        }
        // the next deadline is on the display, not repeated under "Poi"
        expect(
          find.byKey(PivaDeadlinesKeys.group(DateTime(2026, 12, 16))),
          findsNothing,
        );
      },
    );

    testWidgets('a day with an official deadline within the week is lit, as in '
        '"Tutte le scadenze"', (tester) async {
      final friday = pivaPayment(
        'fri',
        kind: 'imposta',
        label: 'Imposta',
        due: DateTime(2026, 12, 18),
        amount: 80,
      );
      await pumpPiva(tester, payments: [inps, friday]);

      final row = find.byKey(PivaDeadlinesKeys.group(DateTime(2026, 12, 18)));
      await tester.ensureVisible(row);
      final sign = tester.widget<PivaSignMark>(
        find.descendant(of: row, matching: find.byType(PivaSignMark)),
      );
      expect(sign.sign, DeadlineSign.lit);
    });

    testWidgets('"Tutte le scadenze" opens the whole calendar', (tester) async {
      await pumpPiva(tester, payments: [inps]);

      await tester.ensureVisible(find.byKey(PivaDeadlinesKeys.all));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(PivaDeadlinesKeys.all));
      await tester.pumpAndSettle();

      expect(find.byKey(PivaDeadlinesScreenKeys.add), findsOneWidget);
      expect(find.text(it.pivaDlGroupDue), findsOneWidget);
    });
  });

  group('nothing next', () {
    testWidgets(
      'no deadline at all: dashes, the lamp out, no button, and the way out stays',
      (tester) async {
        // Gestione Separata with no income has no deadline.
        final p = pivaProfile(fundType: 'gestione_separata');
        expect(calendar(const [], p), isEmpty);
        await pumpPiva(tester, profile: p);

        expect(find.text(it.pivaDlNext), findsOneWidget);
        expect(
          find.descendant(of: display(), matching: find.text('––,––')),
          findsOneWidget,
        );
        expect(find.text(it.pivaDlNothingUpcoming), findsOneWidget);
        expect(lit(tester), isFalse);
        expect(find.byKey(PivaDeadlinesKeys.markPaid), findsNothing);
        expect(inTile('Entro dicembre', nb('0 €')), findsOneWidget);
        expect(inTile('Entro dicembre', '0 scadenze'), findsOneWidget);
        expect(inTile(it.pivaDlNotRecorded, it.pivaDlNone), findsOneWidget);
        expect(find.byKey(PivaDeadlinesKeys.all), findsOneWidget);
      },
    );
  });

  testWidgets(
    'the screen opens on Scadenze, the first of the three tabs, chosen',
    (tester) async {
      await pumpPiva(tester, payments: [inps]);

      final face = tester.widget<AnimatedContainer>(
        find.byKey(InstrumentSegments.faceKey(PivaTab.deadlines)),
      );
      expect(
        (face.decoration as BoxDecoration).color,
        StrumentoTokens.light.inverseFace,
      );
      for (final other in [PivaTab.income, PivaTab.estimate]) {
        expect(
          tester
              .widget<AnimatedContainer>(
                find.byKey(InstrumentSegments.faceKey(other)),
              )
              .decoration,
          isNull,
        );
      }
    },
  );

  testWidgets('at 384 dp nothing overflows and the keys are 48 dp', (
    tester,
  ) async {
    await pumpPiva(tester, payments: [inps, overdue]);

    expect(tester.takeException(), isNull);
    final key = tester.getSize(find.byKey(PivaDeadlinesKeys.markPaid));
    expect(key.height, greaterThanOrEqualTo(46));
    final all = tester.getSize(find.byKey(PivaDeadlinesKeys.all));
    expect(all.height, greaterThanOrEqualTo(48));
  });
}

/// "1.240,00": a sum as the Italian euro prints it, with no currency.
String plainMoneyIt(double v) => NumberFormat.currency(
  locale: 'it_IT',
  symbol: '',
  decimalDigits: 2,
).format(v).trim();
