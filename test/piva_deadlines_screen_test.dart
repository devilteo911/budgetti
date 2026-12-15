import 'package:budgetti/core/piva_rules.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/switch.dart';
import 'package:budgetti/features/piva/piva_deadline_screen.dart';
import 'package:budgetti/features/piva/piva_deadlines_screen.dart';
import 'package:budgetti/features/piva/piva_format.dart';
import 'package:budgetti/features/piva/piva_parts.dart';
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/l10n/app_localizations_it.dart';
import 'package:budgetti/models/piva.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/load_geist.dart';
import 'fixtures/piva_pump.dart';

/// "Tutte le scadenze", state by state of its board: the three sections, the sign
/// in front of each row, the line under its name, the check key that marks it
/// paid, the + of the head. Today is Monday 14 December 2026. The calendar is the
/// engine's over a made-up artigiani profile with no income plus the accountant's
/// saved rows; the figures are read back from it. The ordering and the sign are
/// rules in piva_rules_test.dart.
void main() {
  setUpAll(loadGeist);

  final it = AppLocalizationsIt();
  final en = AppLocalizationsEn();

  // Official and within the week: the lit one.
  final inps = pivaPayment(
    'inps',
    label: 'INPS',
    due: DateTime(2026, 12, 16),
    amount: 1240,
  );
  // Official, past, unpaid: overdue. It replaces the estimate of the November rate.
  final late = pivaPayment(
    'late',
    key: '2026:contributi_fissi3',
    label: 'Rata di novembre',
    due: DateTime(2026, 11, 16),
    amount: 700,
    note: 'Dal commercialista',
  );
  final paid = pivaPayment(
    'paid',
    key: '2026:contributi_fissi2',
    label: 'Rata di agosto',
    due: DateTime(2026, 8, 20),
    amount: 500,
    paid: DateTime(2026, 11, 30),
  );
  final noDate = pivaPayment(
    'nodate',
    kind: 'imposta',
    label: 'Cartella senza data',
    amount: 250,
  );
  final integrativo = pivaPayment(
    'int',
    key: '2026:contributi_integrativo',
    label: 'Contributo integrativo 2025',
    due: DateTime(2026, 12, 31),
    amount: 40,
  );

  List<PivaDeadline> calendar(
    List<PivaPaymentData> payments, [
    PivaProfileData? p,
  ]) => deadlines(p ?? pivaProfile(), const [], payments, pivaToday);

  // A row is found by its key: the paymentId of a saved row, the `key` of an estimate.
  Finder row(String key) => find.byKey(PivaDeadlinesScreenKeys.row(key));
  Finder inRow(String key, Finder what) =>
      find.descendant(of: row(key), matching: what);
  Finder check(String key) => find.byKey(PivaDeadlinesScreenKeys.check(key));
  double top(WidgetTester tester, Finder f) => tester.getTopLeft(f).dy;
  PivaSignMark mark(WidgetTester tester, String key) =>
      tester.widget<PivaSignMark>(inRow(key, find.byType(PivaSignMark)));
  Finder opened() => find.byType(PivaDeadlineScreen);

  Future<void> open(
    WidgetTester tester,
    List<PivaPaymentData> payments, {
    PivaFinance? finance,
    Locale locale = const Locale('it'),
  }) => pumpPiva(
    tester,
    payments: payments,
    finance: finance,
    locale: locale,
    initial: '/piva/deadlines',
  );

  testWidgets(
    'the sections of the board: Da versare, Passate non registrate, Pagate, each with its count',
    (tester) async {
      await open(tester, [inps, late, paid]);
      final s = deadlineSections(calendar([inps, late, paid]), pivaToday);
      expect(s.toPay, isNotEmpty);
      expect(s.unrecorded, isNotEmpty);
      expect(s.paid, hasLength(1));

      final due = find.text(it.pivaDlGroupDue);
      final unrecorded = find.text(it.pivaDlGroupUnrecorded);
      final done = find.text(it.pivaDlGroupPaid);
      expect(find.text('Scadenze'), findsOneWidget, reason: 'the title');
      expect(due, findsOneWidget);
      expect(
        top(tester, due),
        lessThan(top(tester, row('late'))),
        reason: 'the heading leads its rows',
      );
      // each heading is followed by its count
      expect(
        find.descendant(
          of: find.ancestor(of: due, matching: find.byType(Row)).first,
          matching: find.text('${s.toPay.length}'),
        ),
        findsOneWidget,
      );

      // Then the estimates under their own heading, then the paid ones under theirs
      // (the list is lazy: scroll to build them).
      await tester.scrollUntilVisible(
        unrecorded,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(unrecorded, findsOneWidget);
      await tester.scrollUntilVisible(
        done,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(top(tester, unrecorded), lessThan(top(tester, done)));
      expect(top(tester, done), lessThan(top(tester, row('paid'))));
    },
  );

  testWidgets('a section with nothing in it has no heading', (tester) async {
    // Ahead only: a partita IVA opened next year has nothing past, nothing paid.
    final p = pivaProfile(startYear: 2027);
    final s = deadlineSections(calendar(const [], p), pivaToday);
    expect(s.toPay, isNotEmpty);
    expect(s.unrecorded, isEmpty);
    expect(s.paid, isEmpty);
    await pumpPiva(tester, profile: p, initial: '/piva/deadlines');

    expect(find.text(it.pivaDlGroupDue), findsOneWidget);
    expect(find.text(it.pivaDlGroupUnrecorded), findsNothing);
    expect(find.text(it.pivaDlGroupPaid), findsNothing);
  });

  testWidgets('no deadline at all: a line says so, the + stays', (
    tester,
  ) async {
    await pumpPiva(
      tester,
      profile: pivaProfile(fundType: 'gestione_separata'),
      initial: '/piva/deadlines',
    );

    expect(find.text(it.pivaDlEmpty), findsOneWidget);
    expect(find.byKey(PivaDeadlinesScreenKeys.add), findsOneWidget);
    expect(find.text(it.pivaDlGroupDue), findsNothing);
  });

  group('the row: sign, name, line, amount, key', () {
    testWidgets(
      'an official one the lamp lights: the lit dot, "16 dicembre, ufficiale", the check key',
      (tester) async {
        await open(tester, [inps]);

        expect(mark(tester, 'inps').sign, DeadlineSign.lit);
        expect(inRow('inps', find.text('INPS')), findsOneWidget);
        expect(
          inRow('inps', find.text('16 dicembre, ufficiale')),
          findsOneWidget,
        );
        expect(inRow('inps', find.text('1.240,00')), findsOneWidget);
        expect(check('inps'), findsOneWidget);
      },
    );

    testWidgets(
      'an estimate still to come: the hollow dot, the year of another year, no key',
      (tester) async {
        await open(tester, [inps]);
        final next2027 = calendar([
          inps,
        ]).firstWhere((r) => r.estimated && r.dueDate!.year == 2027);
        final id = next2027.key;
        await tester.scrollUntilVisible(
          row(id),
          300,
          scrollable: find.byType(Scrollable).first,
        );

        expect(mark(tester, id).sign, DeadlineSign.estimate);
        expect(
          inRow(
            id,
            find.text('${pivaDay(next2027.dueDate!, 'it', year: true)}, stima'),
          ),
          findsOneWidget,
        );
        expect(
          check(id),
          findsNothing,
          reason: 'nothing to mark: it is not due yet',
        );
      },
    );

    testWidgets(
      'a past estimate is neutral: dashed ring, the year, never the lamp colour, a key to mark it',
      (tester) async {
        await open(tester, [inps]);
        final past = calendar([inps]).firstWhere(
          (r) => deadlineState(r, pivaToday) == DeadlineState.unrecorded,
        );
        await tester.scrollUntilVisible(
          row(past.key),
          300,
          scrollable: find.byType(Scrollable).first,
        );

        expect(mark(tester, past.key).sign, DeadlineSign.unrecorded);
        expect(
          inRow(
            past.key,
            find.text('${pivaDay(past.dueDate!, 'it', year: true)}, stima'),
          ),
          findsOneWidget,
        );
        expect(check(past.key), findsOneWidget);
        final colors = StrumentoTokens.light;
        for (final t in tester.widgetList<Text>(
          inRow(past.key, find.byType(Text)),
        )) {
          expect(t.style?.color, isNot(colors.lampText), reason: t.data);
        }
      },
    );

    testWidgets(
      'a paid one: the check, "Pagata il 30 novembre", muted amount, no key',
      (tester) async {
        await open(tester, [inps, paid]);
        await tester.scrollUntilVisible(
          row('paid'),
          300,
          scrollable: find.byType(Scrollable).first,
        );

        expect(mark(tester, 'paid').sign, DeadlineSign.paid);
        expect(
          inRow('paid', find.text('Pagata il 30 novembre')),
          findsOneWidget,
        );
        expect(inRow('paid', find.text('500,00')), findsOneWidget);
        expect(
          tester.widget<Text>(inRow('paid', find.text('500,00'))).style!.color,
          StrumentoTokens.light.soft,
        );
        expect(check('paid'), findsNothing);
      },
    );

    testWidgets('a paid one in another year says the year', (tester) async {
      final old = pivaPayment(
        'old',
        key: '2025:contributi_fissi1',
        label: 'Rata di febbraio',
        due: DateTime(2025, 2, 17),
        amount: 480,
        paid: DateTime(2025, 2, 10),
      );
      await open(tester, [old]);
      await tester.scrollUntilVisible(
        row('old'),
        300,
        scrollable: find.byType(Scrollable).first,
      );

      expect(
        inRow('old', find.text('Pagata il 10 febbraio 2025')),
        findsOneWidget,
      );
    });

    testWidgets(
      'the note is its own small line; the integrativo says it is a pass-through',
      (tester) async {
        final far = pivaPayment(
          'far',
          label: 'Bollo',
          due: DateTime(2027, 3, 16),
          amount: 100,
        );
        await open(tester, [late, integrativo, far]);

        expect(inRow('late', find.text('Dal commercialista')), findsOneWidget);
        expect(
          inRow('int', find.text('31 dicembre, ufficiale, partita di giro')),
          findsOneWidget,
        );
        // official and past: the lamp rule lights it; official and far: a filled dot
        expect(mark(tester, 'late').sign, DeadlineSign.lit);
        await tester.scrollUntilVisible(
          row('far'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(mark(tester, 'far').sign, DeadlineSign.official);
        expect(
          inRow('far', find.text('16 marzo 2027, ufficiale')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'a saved row with no day reads "Senza data" and last of the open ones',
      (tester) async {
        await open(tester, [noDate, late, inps]);

        expect(
          inRow('nodate', find.text('Senza data, ufficiale')),
          findsOneWidget,
        );
        expect(
          top(tester, row('nodate')),
          greaterThan(top(tester, row('late'))),
        );
        expect(
          top(tester, row('nodate')),
          greaterThan(top(tester, row('inps'))),
        );
      },
    );

    testWidgets(
      'the keys are 48 dp and a screen reader hears which deadline each is for',
      (tester) async {
        final handle = tester.ensureSemantics();
        await open(tester, [inps, late]);

        for (final id in ['inps', 'late']) {
          final size = tester.getSize(check(id));
          expect(size.height, greaterThanOrEqualTo(48), reason: id);
          expect(size.width, greaterThanOrEqualTo(48), reason: id);
        }
        expect(
          find.bySemanticsLabel('${it.pivaDlMarkPaid}: INPS'),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel('${it.pivaDlMarkPaid}: Rata di novembre'),
          findsOneWidget,
        );
        handle.dispose();
      },
    );
  });

  group('the paid ones, latest payment first', () {
    testWidgets('by payment day, then by due day, a missing day last', (
      tester,
    ) async {
      PivaPaymentData p(String id, DateTime paidOn, DateTime? due) =>
          pivaPayment(id, label: id, due: due, paid: paidOn);
      await open(tester, [
        p('a', DateTime(2026, 2, 10), DateTime(2026, 2, 16)),
        p('b', DateTime(2026, 3, 5), DateTime(2026, 3, 16)),
        p('c', DateTime(2026, 3, 5), DateTime(2026, 4, 20)),
        p('d', DateTime(2026, 3, 5), null),
      ]);

      await tester.scrollUntilVisible(
        row('a'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      final order = ['c', 'b', 'd', 'a'];
      for (var i = 1; i < order.length; i++) {
        expect(
          top(tester, row(order[i - 1])),
          lessThan(top(tester, row(order[i]))),
          reason: '${order[i - 1]} before ${order[i]}',
        );
      }
    });
  });

  group('the check key', () {
    testWidgets(
      'on an official row writes at once, paid today, and the toast takes it back',
      (tester) async {
        final finance = PivaFinance();
        await open(tester, [late], finance: finance);

        await tester.tap(check('late'));
        await tester.pumpAndSettle();

        final s = finance.payments.single;
        expect(s.id, 'late');
        expect(s.key, '2026:contributi_fissi3');
        expect(s.kind, 'contributi');
        expect(s.label, 'Rata di novembre');
        expect(s.dueDate, DateTime(2026, 11, 16));
        expect(s.amount, 700);
        expect(s.paidDate, pivaToday);
        expect(s.note, 'Dal commercialista');
        expect(opened(), findsNothing);
        expect(find.text(it.pivaDlMarkedPaid), findsOneWidget);

        await tester.tap(find.text(it.detUndo));
        await tester.pumpAndSettle();
        expect(finance.payments, hasLength(2));
        expect(finance.payments.last.paidDate, isNull);
        expect(finance.payments.last.id, 'late');
      },
    );

    testWidgets(
      'on a past estimate opens the screen on its amount with "Pagata" on, and writes nothing',
      (tester) async {
        final finance = PivaFinance();
        await open(tester, [late], finance: finance);
        final past = calendar([late]).firstWhere(
          (r) => deadlineState(r, pivaToday) == DeadlineState.unrecorded,
        );
        await tester.scrollUntilVisible(
          check(past.key),
          300,
          scrollable: find.byType(Scrollable).first,
        );

        await tester.tap(check(past.key));
        await tester.pumpAndSettle();

        final shown = tester.widget<PivaDeadlineScreen>(opened());
        expect(shown.markPaid, isTrue);
        expect(shown.deadline!.key, past.key);
        expect(shown.canRevert, isFalse);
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

    testWidgets('on a row with no day writes it paid, and opens nothing', (
      tester,
    ) async {
      final finance = PivaFinance();
      await open(tester, [noDate], finance: finance);

      await tester.tap(check('nodate'));
      await tester.pumpAndSettle();

      final s = finance.payments.single;
      expect(s.id, 'nodate');
      expect(s.key, '');
      expect(s.dueDate, isNull);
      expect(s.amount, 250);
      expect(s.paidDate, pivaToday);
      expect(opened(), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'a failing write says so in a toast, never the exception, and the row stays',
      (tester) async {
        final finance = PivaFinance(fail: true);
        await open(tester, [late], finance: finance);

        await tester.tap(check('late'));
        await tester.pumpAndSettle();

        expect(finance.payments, hasLength(1));
        expect(find.text(it.pivaDlSaveError(it.errUnexpected)), findsOneWidget);
        expect(find.textContaining('disk full'), findsNothing);
        expect(row('late'), findsOneWidget);
        expect(check('late'), findsOneWidget);
      },
    );
  });

  group('touching a row, and the +', () {
    for (final (id, label, canRevert) in [
      ('late', 'Rata di novembre', true),
      ('int', 'Contributo integrativo 2025', false),
    ]) {
      testWidgets(
        '"$id" opens the screen; it ${canRevert ? 'can' : 'cannot'} go back to an estimate',
        (tester) async {
          await open(tester, [late, integrativo]);

          await tester.tap(inRow(id, find.text(pivaNoBreak(label))));
          await tester.pumpAndSettle();

          final shown = tester.widget<PivaDeadlineScreen>(opened());
          expect(shown.deadline!.paymentId, id);
          expect(shown.markPaid, isFalse);
          expect(shown.canRevert, canRevert);
        },
      );
    }

    testWidgets('a row with no day opens the screen with its fields', (
      tester,
    ) async {
      await open(tester, [noDate]);

      await tester.tap(inRow('nodate', find.text('Cartella senza data')));
      await tester.pumpAndSettle();

      expect(opened(), findsOneWidget);
      expect(
        find.text(it.pivaDlPickDate),
        findsOneWidget,
        reason: 'the day field is empty',
      );
      expect(
        tester
            .widget<TextField>(
              find.descendant(
                of: find.byKey(PivaDeadlineKeys.label),
                matching: find.byType(TextField),
              ),
            )
            .controller!
            .text,
        'Cartella senza data',
      );
    });

    testWidgets('the + opens the screen on a new deadline', (tester) async {
      await open(tester, const []);

      await tester.tap(find.byKey(PivaDeadlinesScreenKeys.add));
      await tester.pumpAndSettle();

      expect(tester.widget<PivaDeadlineScreen>(opened()).deadline, isNull);
      // the header and the display's label
      expect(find.text(it.pivaDlNew), findsOneWidget);
    });
  });

  testWidgets('the English board: the same sections and lines in English', (
    tester,
  ) async {
    await open(tester, [inps, late, paid], locale: const Locale('en'));

    expect(find.text(en.pivaDlTitle), findsOneWidget);
    expect(find.text(en.pivaDlGroupDue), findsOneWidget);
    expect(find.text(en.pivaDlGroupUnrecorded), findsOneWidget);
    expect(inRow('inps', find.text('December 16, official')), findsOneWidget);
    expect(
      inRow('inps', find.text('€1,240.00')),
      findsNothing,
      reason: 'the currency is not drawn on a row',
    );
    expect(inRow('inps', find.text('1,240.00')), findsOneWidget);
    expect(en.pivaDlMarkPaid, isNot(it.pivaDlMarkPaid));
  });

  testWidgets('at 384 dp nothing overflows, with every kind of row on it', (
    tester,
  ) async {
    await open(tester, [inps, late, paid, noDate, integrativo]);

    expect(tester.takeException(), isNull);
  });
}
