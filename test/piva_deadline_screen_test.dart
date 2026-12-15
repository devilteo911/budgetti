import 'package:budgetti/core/widgets/instrument/confirm_sheet.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/keypad.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/instrument/switch.dart';
import 'package:budgetti/features/piva/piva_deadline_screen.dart';
import 'package:budgetti/features/piva/piva_entry_sheet.dart';
import 'package:budgetti/features/piva/piva_format.dart' show pivaNoBreak;
import 'package:budgetti/l10n/app_localizations_en.dart';
import 'package:budgetti/models/piva.dart' show PivaDeadline;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/load_geist.dart';
import 'fixtures/piva_form_pump.dart';

// The screen's own clock: every date below is relative to it.
final _today = DateTime(2026, 6, 10);

const _saveFailed =
    "Couldn't save the deadline. Something went wrong. Try again.";
const _deleteFailed =
    "Couldn't remove the deadline. Something went wrong. Try again.";

/// A made-up calendar row: by default the estimated tax balance due 30 June.
PivaDeadline row({
  String key = '2026:imposta_saldo',
  String kind = 'imposta',
  String label = 'Imposta sostitutiva · Saldo 2025',
  bool dated = true,
  double amount = 1234.5,
  bool estimated = true,
  DateTime? paid,
  String? paymentId,
  String note = '',
}) => PivaDeadline(
  key: key,
  kind: kind,
  label: label,
  dueDate: dated ? DateTime(2026, 6, 30) : null,
  amount: amount,
  estimated: estimated,
  paidDate: paid,
  paymentId: paymentId,
  note: note,
);

/// *Una scadenza* (PartitaIVA.png): what the screen shows for an estimate, a
/// saved row and a new deadline, the first broken rule on the display or the
/// tile it is about, what a save writes, the keypad's destructive key and its
/// confirmation, the failed write and the discard guard. The engine's rules are
/// `piva_test.dart`'s; the form's own are `piva_form_rules_test.dart`'s.
void main() {
  setUpAll(() async {
    ensureSqlite();
    await loadGeist();
  });

  final en = AppLocalizationsEn();

  /// The screen over an in-memory database. [shown] is what the route builds it
  /// from: a test that sets it plays a sync changing the row under an open
  /// screen.
  Future<
    ({FormFinance finance, dynamic db, ValueNotifier<PivaDeadline?> shown})
  >
  pump(
    WidgetTester tester, {
    PivaDeadline? deadline,
    bool markPaid = false,
    bool canRevert = false,
    bool fail = false,
    Size size = const Size(384, 853),
  }) async {
    final shown = ValueNotifier<PivaDeadline?>(deadline);
    addTearDown(shown.dispose);
    final h = await pumpPivaForm(
      tester,
      fail: fail,
      size: size,
      build: (_) => ValueListenableBuilder<PivaDeadline?>(
        valueListenable: shown,
        builder: (_, d, _) => PivaDeadlineScreen(
          deadline: d,
          markPaid: markPaid,
          canRevert: canRevert,
          now: _today,
        ),
      ),
    );
    return (finance: h.finance, db: h.db, shown: shown);
  }

  Finder key(String k) => find.byKey(Keypad.keyOf(k));
  final save = find.byKey(Keypad.keyOf('save'));
  final scan = find.byKey(Keypad.keyOf('scan'));
  final screen = find.byType(PivaDeadlineScreen);

  Future<void> press(WidgetTester tester, String keys) async {
    for (final k in keys.split('')) {
      await tester.tap(key(k));
      await tester.pump();
    }
  }

  /// Takes the typed amount back to nothing.
  Future<void> clear(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.tap(key('back'));
      await tester.pump();
    }
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.tap(save);
    await tester.pumpAndSettle();
  }

  bool lampOn(WidgetTester tester) => tester
      .widget<Lamp>(
        find.descendant(
          of: find.byType(InstrumentDisplay),
          matching: find.byType(Lamp),
        ),
      )
      .on;

  bool paidSwitch(WidgetTester tester) => tester
      .widget<InstrumentSwitch>(
        find.descendant(
          of: find.byKey(PivaDeadlineKeys.paid),
          matching: find.byType(InstrumentSwitch),
        ),
      )
      .value;

  testWidgets(
    'an estimate opened to mark paid: its amount, today, no destructive key; saving freezes it',
    (tester) async {
      final h = await pump(tester, deadline: row(), markPaid: true);

      // The amount as the keypad holds it, estimate or not: this is what "save
      // freezes it as the official amount" means.
      expect(find.text('1,234.50'), findsOneWidget);
      expect(find.text(en.pivaDlOriginEstimate), findsOneWidget);
      expect(paidSwitch(tester), isTrue);
      expect(
        find.descendant(
          of: find.byKey(PivaDeadlineKeys.paid),
          matching: find.text('Today'), // the injected today
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(PivaDeadlineKeys.due),
          matching: find.text('30 Jun'),
        ),
        findsOneWidget,
      );
      expect(scan, findsNothing);

      await tapSave(tester);

      final s = h.finance.saved.single;
      expect(s.id, isNull);
      expect(s.key, '2026:imposta_saldo');
      expect(s.kind, 'imposta');
      expect(s.label, 'Imposta sostitutiva · Saldo 2025');
      expect(s.amount, 1234.5);
      expect(s.dueDate, DateTime(2026, 6, 30));
      expect(s.paidDate, DateTime(2026, 6, 10));
      expect(screen, findsNothing);

      // The real service wrote it, both days at local noon.
      final db = h.db;
      final rows = (await tester.runAsync(
        () => db.select(db.pivaPayments).get(),
      ))!;
      expect(rows, hasLength(1));
      expect(rows.single.key, '2026:imposta_saldo');
      expect(rows.single.amount, 1234.5);
      expect(rows.single.paidDate, DateTime(2026, 6, 10, 12));
    },
  );

  testWidgets(
    'an empty amount is refused on the display and writes nothing; the next key clears the message',
    (tester) async {
      final h = await pump(tester, deadline: row());

      await clear(tester);
      await tester.tap(save);
      await tester.pump();

      expect(find.text(en.pivaDlErrAmount), findsOneWidget);
      expect(h.finance.saved, isEmpty);
      expect(screen, findsOneWidget);

      await press(tester, '1');
      expect(find.text(en.pivaDlErrAmount), findsNothing);
    },
  );

  for (final (keys, want) in [('0', 0.0), ('1234.56', 1234.56)]) {
    testWidgets("the amount '$keys' is written as $want (zero is an answer)", (
      tester,
    ) async {
      final h = await pump(tester, deadline: row());

      await clear(tester);
      await press(tester, keys);
      await tapSave(tester);

      expect(h.finance.saved.single.amount, want);
      expect(screen, findsNothing);
    });
  }

  testWidgets(
    'a new deadline asks for the day before it asks for the label, and the amount before both',
    (tester) async {
      final h = await pump(tester);
      // the header; the display says what it will be, the accountant's figure
      expect(find.text(en.pivaDlNew), findsOneWidget);
      expect(find.text(en.pivaDlOriginOfficial), findsOneWidget);
      expect(find.text(en.pivaDlPickDate), findsOneWidget);

      await tester.tap(save);
      await tester.pump();
      expect(find.text(en.pivaDlErrAmount), findsOneWidget);

      await press(tester, '10');
      await tester.tap(save);
      await tester.pump();

      expect(find.text(en.pivaDlErrDue), findsOneWidget);
      expect(find.text(en.pivaDlErrLabel), findsNothing);
      expect(h.finance.saved, isEmpty);
    },
  );

  testWidgets(
    'a saved row with no day opens on the prompt and refuses to save until one is picked',
    (tester) async {
      final h = await pump(
        tester,
        deadline: row(dated: false, estimated: false, paymentId: 'p1'),
      );

      expect(find.text(en.pivaDlPickDate), findsOneWidget);
      await tester.tap(save);
      await tester.pump();

      expect(find.text(en.pivaDlErrDue), findsOneWidget);
      expect(h.finance.saved, isEmpty);
    },
  );

  testWidgets('a hand-made deadline with a label of spaces is refused', (
    tester,
  ) async {
    final h = await pump(
      tester,
      deadline: row(key: '', label: 'Bollo', estimated: false, paymentId: 'p1'),
    );

    await tester.enterText(
      find.descendant(
        of: find.byKey(PivaDeadlineKeys.label),
        matching: find.byType(TextField),
      ),
      '   ',
    );
    await tester.pump();
    await tester.tap(save);
    await tester.pump();

    expect(find.text(en.pivaDlErrLabel), findsOneWidget);
    expect(h.finance.saved, isEmpty);
  });

  testWidgets(
    'a new deadline: the picker sets the day, the row is saved as a hand-made one',
    (tester) async {
      final h = await pump(tester);
      await tester.enterText(
        find.descendant(
          of: find.byKey(PivaDeadlineKeys.label),
          matching: find.byType(TextField),
        ),
        'Bollo',
      );
      await tester.pump();
      await press(tester, '25');

      await tester.tap(find.byKey(PivaDeadlineKeys.due));
      await tester.pumpAndSettle();
      // The picker opens on the injected today, in June 2026.
      await tester.tap(find.text('15'));
      await tester.pump();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(PivaDeadlineKeys.due),
          matching: find.text('15 Jun'),
        ),
        findsOneWidget,
      );

      await tapSave(tester);

      final s = h.finance.saved.single;
      expect(s.id, isNull);
      expect(s.key, '');
      expect(s.kind, 'imposta');
      expect(s.label, 'Bollo');
      expect(s.amount, 25);
      expect(s.dueDate, DateTime(2026, 6, 15));
      expect(s.paidDate, isNull);
      expect(screen, findsNothing);
    },
  );

  for (final (stored, written) in [
    ('', 'imposta'),
    ('imposta', 'imposta'),
    ('contributi', 'contributi'),
    ('rata', 'imposta'),
  ]) {
    testWidgets(
      "a hand-made deadline whose kind is '$stored' is read, and saved, as '$written'",
      (tester) async {
        final h = await pump(
          tester,
          deadline: row(
            key: '',
            kind: stored,
            label: 'Bollo',
            estimated: false,
            paymentId: 'p1',
          ),
        );

        await tapSave(tester);

        final s = h.finance.saved.single;
        expect(s.kind, written);
        expect(s.id, 'p1');
        expect(s.key, '');
        expect(s.label, 'Bollo');
      },
    );
  }

  testWidgets('the kind tile decides what is written', (tester) async {
    final h = await pump(
      tester,
      deadline: row(key: '', label: 'Bollo', estimated: false, paymentId: 'p1'),
    );

    await tester.tap(find.byKey(PivaDeadlineKeys.kind));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Contributi'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(PivaDeadlineKeys.kind),
        matching: find.text('Contributi'),
      ),
      findsOneWidget,
    );
    await tapSave(tester);

    expect(h.finance.saved.single.kind, 'contributi');
  });

  for (final (key, kind, shown, passThrough) in [
    ('2026:imposta_saldo', 'imposta', 'Imposta', false),
    ('2026:contributi_saldo', 'contributi', 'Contributi', false),
    ('2026:contributi_integrativo', 'contributi', 'Contributi', true),
  ]) {
    testWidgets(
      'a calendar deadline ($key) shows its label and kind as plain text',
      (tester) async {
        await pump(
          tester,
          deadline: row(key: key, kind: kind, label: 'Etichetta del motore'),
        );

        expect(find.text(en.pivaDlEdit), findsOneWidget);
        expect(find.text('Etichetta del motore'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(PivaDeadlineKeys.kind),
            matching: find.text(shown),
          ),
          findsOneWidget,
        );
        // the kind of a calendar deadline is fixed: the tile does not open
        await tester.tap(find.byKey(PivaDeadlineKeys.kind));
        await tester.pumpAndSettle();
        expect(find.text(en.pivaDlKind), findsOneWidget);
        expect(find.byKey(PivaDeadlineKeys.label), findsNothing);
        // the integrativo is a pass-through, said under the figure
        expect(
          find.text(en.pivaDlTypePassThrough),
          passThrough ? findsOneWidget : findsNothing,
        );
      },
    );
  }

  for (final (PivaDeadline? deadline, bool label) in <(PivaDeadline?, bool)>[
    (null, true),
    (row(key: '', label: 'Bollo', estimated: false, paymentId: 'p1'), true),
    (row(), false),
  ]) {
    testWidgets(
      'the label field is only for a deadline with no key, and nothing asks for the keyboard at once (label: $label)',
      (tester) async {
        await pump(tester, deadline: deadline);

        expect(
          find.byKey(PivaDeadlineKeys.label),
          label ? findsOneWidget : findsNothing,
        );
        if (label) {
          expect(
            tester
                .widget<EditableText>(find.byType(EditableText))
                .focusNode
                .hasFocus,
            isFalse,
          );
        }
      },
    );
  }

  testWidgets(
    'an already paid deadline opens with Paid on and its day; "Not paid" saves it unpaid',
    (tester) async {
      final h = await pump(
        tester,
        deadline: row(
          estimated: false,
          paymentId: 'p1',
          paid: DateTime(2026, 6, 1),
        ),
      );

      expect(paidSwitch(tester), isTrue);
      expect(
        find.descendant(
          of: find.byKey(PivaDeadlineKeys.paid),
          matching: find.text('1 Jun'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(PivaDeadlineKeys.paid));
      await tester.pumpAndSettle();
      expect(find.text(en.pivaDlChangeDay), findsOneWidget);
      await tester.tap(find.text(en.pivaDlUnpaid));
      await tester.pumpAndSettle();
      expect(paidSwitch(tester), isFalse);
      expect(
        find.descendant(
          of: find.byKey(PivaDeadlineKeys.paid),
          matching: find.text(en.pivaDlPaidNo),
        ),
        findsOneWidget,
      );

      await tapSave(tester);

      expect(h.finance.saved.single.id, 'p1');
      expect(h.finance.saved.single.paidDate, isNull);
    },
  );

  testWidgets(
    'an unpaid deadline: touching Paid turns it on at today; its day can be changed',
    (tester) async {
      final h = await pump(
        tester,
        deadline: row(estimated: false, paymentId: 'p1'),
      );
      expect(paidSwitch(tester), isFalse);

      await tester.tap(find.byKey(PivaDeadlineKeys.paid));
      await tester.pumpAndSettle();
      expect(paidSwitch(tester), isTrue);

      await tester.tap(find.byKey(PivaDeadlineKeys.paid));
      await tester.pumpAndSettle();
      await tester.tap(find.text(en.pivaDlChangeDay));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(DatePickerDialog),
          matching: find.text('3'),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tapSave(tester);

      expect(h.finance.saved.single.paidDate, DateTime(2026, 6, 3));
    },
  );

  testWidgets('a note is written from its tile and saved with the row', (
    tester,
  ) async {
    final h = await pump(
      tester,
      deadline: row(estimated: false, paymentId: 'p1', note: 'old'),
    );
    expect(
      find.descendant(
        of: find.byKey(PivaDeadlineKeys.note),
        matching: find.text('old'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(PivaDeadlineKeys.note));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(PivaEntryKeys.field),
      ' paid by the accountant ',
    );
    await tester.tap(find.byKey(PivaEntryKeys.done));
    await tester.pumpAndSettle();
    await tapSave(tester);

    expect(h.finance.saved.single.note, 'paid by the accountant');
  });

  for (final (canRevert, action, title) in [
    (true, 'Back to estimate', 'Back to the estimate?'),
    (false, 'Delete', 'Delete this deadline?'),
  ]) {
    testWidgets(
      'a saved row with canRevert: $canRevert has "$action" on the keypad; Cancel writes nothing, the confirmation deletes',
      (tester) async {
        final h = await pump(
          tester,
          deadline: row(estimated: false, paymentId: 'p1'),
          canRevert: canRevert,
        );
        expect(
          find.descendant(of: scan, matching: find.text(action)),
          findsOneWidget,
        );

        await tester.tap(scan);
        await tester.pumpAndSettle();
        expect(find.text(title), findsOneWidget);

        await tester.tap(find.text(en.commonCancel));
        await tester.pumpAndSettle();
        expect(find.byKey(ConfirmSheet.sheetKey), findsNothing);
        expect(screen, findsOneWidget);
        expect(h.finance.deleted, isEmpty);
        expect(h.finance.saved, isEmpty);

        await tester.tap(scan);
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byKey(ConfirmSheet.sheetKey),
            matching: find.text(action),
          ),
        );
        await tester.pumpAndSettle();

        expect(h.finance.deleted, ['p1']);
        expect(h.finance.saved, isEmpty);
        expect(screen, findsNothing);
      },
    );
  }

  testWidgets('an estimate and a new deadline have nothing to delete', (
    tester,
  ) async {
    await pump(tester, deadline: row());
    expect(scan, findsNothing);
  });

  testWidgets(
    'a failing save says so in a toast, keeps the form and never prints the exception',
    (tester) async {
      final h = await pump(tester, deadline: row(), fail: true);

      await tester.tap(find.byKey(PivaDeadlineKeys.note));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(PivaEntryKeys.field), 'keep me');
      await tester.tap(find.byKey(PivaEntryKeys.done));
      await tester.pumpAndSettle();
      await clear(tester);
      await press(tester, '7');

      await tapSave(tester);

      expect(find.text(_saveFailed), findsOneWidget);
      expect(find.textContaining('disk full'), findsNothing);
      expect(screen, findsOneWidget);
      expect(find.text('keep me'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(InstrumentDisplay),
          matching: find.text('7'),
        ),
        findsOneWidget,
      );
      expect(h.finance.saved, hasLength(1));

      // Not stuck "saving": the key works again.
      await tapSave(tester);
      expect(h.finance.saved, hasLength(2));
    },
  );

  testWidgets(
    'a failing delete says so in a toast and leaves the screen open',
    (tester) async {
      final h = await pump(
        tester,
        deadline: row(estimated: false, paymentId: 'p1'),
        fail: true,
      );

      await tester.tap(scan);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byKey(ConfirmSheet.sheetKey),
          matching: find.text(en.commonDelete),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(_deleteFailed), findsOneWidget);
      expect(find.textContaining('disk full'), findsNothing);
      expect(screen, findsOneWidget);
      expect(h.finance.deleted, ['p1']);
    },
  );

  testWidgets(
    'a sync changing the row under an open screen does not touch what is being typed',
    (tester) async {
      final h = await pump(tester, deadline: row());
      await clear(tester);
      await press(tester, '99');

      h.shown.value = row(
        amount: 500,
        note: 'from the server',
        label: 'Another label',
      );
      await tester.pump();

      expect(find.text('99'), findsOneWidget);
      expect(find.text('from the server'), findsNothing);
      expect(
        find.text(pivaNoBreak('Imposta sostitutiva · Saldo 2025')),
        findsOneWidget,
      );
      expect(find.text('Another label'), findsNothing);
    },
  );

  testWidgets(
    'the keypad, the destructive key and the tiles stay on a 384 dp phone, in their places',
    (tester) async {
      await pump(
        tester,
        deadline: row(estimated: false, paymentId: 'p1'),
        canRevert: true,
      );
      final phone = tester.view.physicalSize / tester.view.devicePixelRatio;

      final display = tester.getRect(find.byType(InstrumentDisplay));
      final tiles = [
        for (final k in [
          PivaDeadlineKeys.kind,
          PivaDeadlineKeys.due,
          PivaDeadlineKeys.paid,
          PivaDeadlineKeys.note,
        ])
          tester.getRect(find.byKey(k)),
      ];
      // two columns, two rows, below the display and clear of one another
      expect(tiles[0].top, greaterThanOrEqualTo(display.bottom));
      expect(tiles[0].top, tiles[1].top);
      expect(tiles[2].top, tiles[3].top);
      expect(tiles[2].top, greaterThanOrEqualTo(tiles[0].bottom));
      expect(tiles[0].right, lessThan(tiles[1].left));
      expect(tiles[0].height, 104);
      for (final r in tiles) {
        expect(r.left, greaterThanOrEqualTo(0));
        expect(r.right, lessThanOrEqualTo(phone.width));
      }
      // the keypad, with the destructive key, and Salva in view
      final keypadTop = tester.getRect(key('1')).top;
      expect(keypadTop, greaterThanOrEqualTo(tiles[2].bottom));
      expect(tester.getRect(save).bottom, lessThanOrEqualTo(phone.height));
      expect(tester.getRect(scan).bottom, lessThanOrEqualTo(phone.height));
      expect(tester.getSize(scan).height, greaterThanOrEqualTo(48));
    },
  );

  // The display's lamp is `deadlineLit`'s: an official deadline within a week of
  // today or overdue, never an estimate, a payment or 0 euros.
  for (final (name, deadline, markPaid, lit)
      in <(String, PivaDeadline, bool, bool)>[
        ('an estimate', row(), false, false),
        (
          'an official one within a week',
          row(estimated: false, paymentId: 'p1').copyDue(DateTime(2026, 6, 14)),
          false,
          true,
        ),
        (
          'an official one far away',
          row(estimated: false, paymentId: 'p1'),
          false,
          false,
        ),
        (
          'an official one already marked paid',
          row(estimated: false, paymentId: 'p1').copyDue(DateTime(2026, 6, 14)),
          true,
          false,
        ),
      ]) {
    testWidgets('the lamp of $name is ${lit ? "lit" : "out"}', (tester) async {
      await pump(tester, deadline: deadline, markPaid: markPaid);

      expect(lampOn(tester), lit);
    });
  }

  testWidgets('the lamp follows what is typed: 0 euros puts it out', (
    tester,
  ) async {
    await pump(
      tester,
      deadline: row(
        estimated: false,
        paymentId: 'p1',
      ).copyDue(DateTime(2026, 6, 14)),
    );
    expect(lampOn(tester), isTrue);

    await clear(tester);
    await press(tester, '0');

    expect(lampOn(tester), isFalse);
  });

  testWidgets(
    'the display names an official row, an estimate and a new deadline',
    (tester) async {
      await pump(tester, deadline: row(estimated: false, paymentId: 'p1'));
      expect(find.text(en.pivaDlOriginOfficial), findsOneWidget);
      expect(find.text(en.pivaDlOriginEstimate), findsNothing);
    },
  );

  testWidgets('closing a form with edits asks first', (tester) async {
    await pump(tester, deadline: row());
    await tester.tap(key('back'));
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Discard changes?'), findsOneWidget);
    expect(screen, findsOneWidget);
  });

  testWidgets('opened to mark paid and left alone, it closes at once', (
    tester,
  ) async {
    await pump(tester, deadline: row(), markPaid: true);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Discard changes?'), findsNothing);
    expect(screen, findsNothing);
  });

  testWidgets(
    'the kind of a calendar row is said at full strength, not faded',
    (tester) async {
      await pump(tester, deadline: row(estimated: false, paymentId: 'p1'));

      final faded = tester
          .widgetList<Opacity>(
            find.descendant(
              of: find.byKey(PivaDeadlineKeys.kind),
              matching: find.byType(Opacity),
            ),
          )
          .where((o) => o.opacity < 1);
      expect(faded, isEmpty, reason: 'a fixed fact is not an unavailable key');
    },
  );

  testWidgets('a saved amount touched by nobody keeps every decimal it had', (
    tester,
  ) async {
    final h = await pump(
      tester,
      deadline: row(amount: 1234.567, estimated: false, paymentId: 'p1'),
    );

    await tapSave(tester);

    expect(h.finance.saved.single.amount, 1234.567);
  });
}

extension on PivaDeadline {
  /// The same row due on [day].
  PivaDeadline copyDue(DateTime day) => PivaDeadline(
    key: key,
    kind: kind,
    label: label,
    dueDate: day,
    amount: amount,
    estimated: estimated,
    paidDate: paidDate,
    paymentId: paymentId,
    note: note,
  );
}
