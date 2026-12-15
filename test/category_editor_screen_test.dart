import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/core/widgets/instrument/confirm_sheet.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/core/widgets/instrument/segments.dart';
import 'package:budgetti/features/settings/category_editor_screen.dart';
import 'package:budgetti/models/category.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/load_geist.dart';
import 'fixtures/manage_pump.dart';

final _bills = Category(
  id: 'c1',
  userId: 'u',
  name: 'Bills',
  iconCode: Icons.receipt_long.codePoint,
  colorHex: 0xFF2196F3,
  colorSlot: 5,
  type: 'expense',
  description: 'Gas and light',
);

/// *Modifica categoria* (KitImpostazioni.png): the category on the display, the
/// name, the kind, an optional description and the icons as tiles; no colour to
/// choose (ADR 0002). It writes by itself, closes on a save, and every way out
/// goes through the discard guard.
void main() {
  setUpAll(() async {
    ensureSqlite();
    await loadGeist();
  });

  Future<({FinanceService finance})> open(
    WidgetTester tester, {
    Category? category,
    String type = 'expense',
    Locale locale = const Locale('en'),
    bool failing = false,
  }) async {
    final h = await pumpManage(
      tester,
      locale: locale,
      failing: failing,
      screen: CategoryEditorScreen(category: category, type: type),
      seed: (f) async {
        if (category != null) await f.addCategory(category);
      },
    );
    return (finance: h.finance);
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(CategoryEditorKeys.save));
    await tester.tap(find.byKey(CategoryEditorKeys.save));
    await tester.pumpAndSettle();
  }

  Future<void> pickIcon(WidgetTester tester, IconData icon) async {
    final k = find.byKey(CategoryEditorKeys.icon(icon.codePoint));
    await tester.ensureVisible(k);
    await tester.pumpAndSettle();
    await tester.tap(k);
    await tester.pump();
  }

  Future<List<Category>> stored(FinanceService finance) =>
      finance.getCategories();

  manageTest('a new expense category: the display names its kind', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('New category'), findsWidgets);
    final d = tester.widget<InstrumentDisplay>(find.byType(InstrumentDisplay));
    expect(d.label, 'Expense');
    expect(find.byKey(CategoryEditorKeys.delete), findsNothing);
  });

  manageTest('the display follows the name and the icon as they change', (
    tester,
  ) async {
    await open(tester);

    await tester.enterText(find.byKey(CategoryEditorKeys.name), 'Restaurants');
    await tester.pump();
    await pickIcon(tester, Icons.restaurant);
    await tester.pump();

    final d = tester.widget<InstrumentDisplay>(find.byType(InstrumentDisplay));
    expect(d.figure, 'Restaurants');
    expect(
      find.descendant(
        of: find.byKey(CategoryEditorKeys.preview),
        matching: find.byIcon(Icons.restaurant),
      ),
      findsOneWidget,
    );
  });

  manageTest(
    'a category with an icon code the picker does not know shows its name\'s icon',
    (tester) async {
      await open(
        tester,
        category: Category(
          id: 'c9',
          userId: 'u',
          name: 'Groceries',
          iconCode: 0,
          colorHex: 0xFF4CAF50,
          type: 'expense',
        ),
      );

      // the one the list draws for it
      expect(
        find.descendant(
          of: find.byKey(CategoryEditorKeys.preview),
          matching: find.byIcon(Icons.local_grocery_store),
        ),
        findsOneWidget,
      );
    },
  );

  manageTest('a failed save is said in a toast and the screen stays', (
    tester,
  ) async {
    await open(tester, failing: true);

    await tester.enterText(find.byKey(CategoryEditorKeys.name), 'Pets');
    await tester.pump();
    await tapSave(tester);

    expect(
      find.text('Error: Something went wrong. Try again.'),
      findsOneWidget,
    );
    expect(find.byType(CategoryEditorScreen), findsOneWidget);
  });

  manageTest('the kind segments change what the display says', (tester) async {
    await open(tester);

    await tester.tap(find.byKey(InstrumentSegments.hitKey('income')));
    await tester.pump();

    expect(
      tester.widget<InstrumentDisplay>(find.byType(InstrumentDisplay)).label,
      'Income',
    );
  });

  manageTest('a new income category opens on Income', (tester) async {
    await open(tester, type: 'income');

    expect(
      tester.widget<InstrumentDisplay>(find.byType(InstrumentDisplay)).label,
      'Income',
    );
  });

  manageTest('an existing category opens with what it holds', (tester) async {
    await open(tester, category: _bills);

    expect(find.text('Edit category'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(CategoryEditorKeys.name))
          .controller!
          .text,
      'Bills',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(CategoryEditorKeys.description))
          .controller!
          .text,
      'Gas and light',
    );
    expect(find.byKey(CategoryEditorKeys.delete), findsOneWidget);
  });

  manageTest('no name: the tile says so and nothing is written', (
    tester,
  ) async {
    final h = await open(tester);
    final before = (await stored(h.finance)).length;

    await tapSave(tester);

    expect(find.text('Enter a name.'), findsOneWidget);
    expect(find.byType(CategoryEditorScreen), findsOneWidget);
    expect((await stored(h.finance)).length, before);
  });

  manageTest(
    'a new expense category still gets its palette slot, the web draws it',
    (tester) async {
      final h = await open(tester);

      await tester.enterText(find.byKey(CategoryEditorKeys.name), 'Pets');
      await tester.pump();
      await pickIcon(tester, Icons.pets);
      await tapSave(tester);

      expect(find.byType(CategoryEditorScreen), findsNothing);
      final row = (await stored(
        h.finance,
      )).singleWhere((c) => c.name == 'Pets');
      expect(row.colorSlot, isNotNull);
      expect(row.colorSlot, inInclusiveRange(0, 7));
      expect(row.type, 'expense');
      expect(row.iconCode, Icons.pets.codePoint);
      expect(row.description, isNull);
    },
  );

  manageTest('a new income category takes no slot, as before', (tester) async {
    final h = await open(tester, type: 'income');

    await tester.enterText(find.byKey(CategoryEditorKeys.name), 'Gifts');
    await tester.pump();
    await tapSave(tester);

    final row = (await stored(h.finance)).singleWhere((c) => c.name == 'Gifts');
    expect(row.type, 'income');
    expect(row.colorSlot, isNull);
  });

  manageTest('the description is trimmed, and saved when typed', (
    tester,
  ) async {
    final h = await open(tester);

    await tester.enterText(find.byKey(CategoryEditorKeys.name), 'Pets');
    await tester.pump();
    await tester.enterText(
      find.byKey(CategoryEditorKeys.description),
      '  vet and food ',
    );
    await tester.pump();
    await tapSave(tester);

    final row = (await stored(h.finance)).singleWhere((c) => c.name == 'Pets');
    expect(row.description, 'vet and food');
  });

  manageTest(
    'editing keeps the stored colour and slot: no picker touches them',
    (tester) async {
      final h = await open(tester, category: _bills);

      await tester.enterText(find.byKey(CategoryEditorKeys.name), 'Utilities');
      await tester.pump();
      await pickIcon(tester, Icons.home);
      await tapSave(tester);

      final rows = await stored(h.finance);
      final row = rows.singleWhere((c) => c.id == 'c1');
      expect(rows.where((c) => c.name == 'Utilities'), hasLength(1));
      expect(row.colorHex, 0xFF2196F3);
      expect(row.colorSlot, 5);
      expect(row.iconCode, Icons.home.codePoint);
    },
  );

  manageTest('Delete asks first; confirming removes the category', (
    tester,
  ) async {
    final h = await open(tester, category: _bills);

    await tester.ensureVisible(find.byKey(CategoryEditorKeys.delete));
    await tester.tap(find.byKey(CategoryEditorKeys.delete));
    await tester.pumpAndSettle();
    expect(find.byType(ConfirmSheet), findsOneWidget);
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();

    expect(find.byType(CategoryEditorScreen), findsNothing);
    expect((await stored(h.finance)).where((c) => c.id == 'c1'), isEmpty);
  });

  manageTest('Delete then Cancel keeps it', (tester) async {
    final h = await open(tester, category: _bills);

    await tester.ensureVisible(find.byKey(CategoryEditorKeys.delete));
    await tester.tap(find.byKey(CategoryEditorKeys.delete));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.byType(CategoryEditorScreen), findsOneWidget);
    expect((await stored(h.finance)).where((c) => c.id == 'c1'), hasLength(1));
  });

  group('the discard guard', () {
    manageTest('closing after a typed change asks before discarding it', (
      tester,
    ) async {
      await open(tester, category: _bills);

      await tester.enterText(find.byKey(CategoryEditorKeys.name), 'Bills 2');
      await tester.pump();
      await tester.tap(find.byType(RoundKey).first);
      await tester.pumpAndSettle();

      expect(find.byType(ConfirmSheet), findsOneWidget);
      expect(find.text('Discard changes?'), findsOneWidget);
      expect(find.byType(CategoryEditorScreen), findsOneWidget);
    });

    manageTest('closing after typing only a description asks too', (
      tester,
    ) async {
      await open(tester, category: _bills);

      await tester.enterText(find.byKey(CategoryEditorKeys.description), 'x');
      await tester.pump();
      await tester.tap(find.byType(RoundKey).first);
      await tester.pumpAndSettle();

      expect(find.text('Discard changes?'), findsOneWidget);
    });

    manageTest('closing an untouched form closes it at once', (tester) async {
      await open(tester, category: _bills);

      await tester.tap(find.byType(RoundKey).first);
      await tester.pumpAndSettle();

      expect(find.byType(CategoryEditorScreen), findsNothing);
    });

    manageTest('Discard drops the change and closes', (tester) async {
      final h = await open(tester, category: _bills);

      await tester.enterText(find.byKey(CategoryEditorKeys.name), 'Bills 2');
      await tester.pump();
      await tester.tap(find.byType(RoundKey).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();

      expect(find.byType(CategoryEditorScreen), findsNothing);
      expect(
        (await stored(h.finance)).singleWhere((c) => c.id == 'c1').name,
        'Bills',
      );
    });
  });

  group('the icon groups are named in the app language', () {
    for (final (tag, locale, first, other) in [
      ('it', const Locale('it'), 'Più comuni', 'Common'),
      ('en', const Locale('en'), 'Common', 'Più comuni'),
    ]) {
      manageTest('[$tag] the picker names its first group', (tester) async {
        await open(tester, category: _bills, locale: locale);

        expect(find.text(first), findsOneWidget);
        expect(find.text(other), findsNothing);
      });
    }
  });
}
