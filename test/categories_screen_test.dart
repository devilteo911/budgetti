import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/confirm_sheet.dart';
import 'package:budgetti/core/widgets/instrument/segments.dart';
import 'package:budgetti/features/settings/categories_screen.dart';
import 'package:budgetti/features/settings/category_editor_screen.dart';
import 'package:budgetti/models/category.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/load_geist.dart';
import 'fixtures/manage_pump.dart';

Category _cat(
  String name,
  String type, {
  IconData icon = Icons.restaurant,
  int color = 0xFFE91E63,
}) => Category(
  id: 'id_$name',
  userId: 'u',
  name: name,
  iconCode: icon.codePoint,
  colorHex: color,
  type: type,
);

Future<void> _seed(FinanceService f) async {
  await f.addCategory(_cat('Home', 'expense', icon: Icons.home));
  await f.addCategory(_cat('Groceries', 'expense', icon: Icons.shopping_cart));
  await f.addCategory(_cat('Dining', 'expense'));
  await f.addCategory(_cat('Salary', 'income', icon: Icons.work));
}

/// *Categorie* (KitImpostazioni.png): a grid in place of the list, expenses and
/// income apart, a touch on a cell to edit it, and *Ripristina predefiniti* at the
/// foot. No colour is drawn for a category (ADR 0002), no swipe deletes one: the
/// deletion lives inside the editor.
void main() {
  setUpAll(() async {
    ensureSqlite();
    await loadGeist();
  });

  manageTest('the grid shows the expense categories first', (tester) async {
    await pumpManage(tester, screen: const CategoriesScreen(), seed: _seed);

    expect(find.text('Categories'), findsOneWidget);
    for (final n in ['Home', 'Groceries', 'Dining']) {
      expect(find.text(n), findsOneWidget);
    }
    expect(find.text('Salary'), findsNothing);
  });

  manageTest('the Income segment swaps the grid', (tester) async {
    await pumpManage(tester, screen: const CategoriesScreen(), seed: _seed);

    await tester.tap(find.byKey(InstrumentSegments.hitKey('income')));
    await tester.pumpAndSettle();

    expect(find.text('Salary'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
  });

  manageTest('in Italian: the board\'s words', (tester) async {
    await pumpManage(
      tester,
      screen: const CategoriesScreen(),
      seed: _seed,
      locale: const Locale('it'),
    );

    expect(find.text('Categorie'), findsOneWidget);
    expect(find.text('Spese'), findsOneWidget);
    expect(find.text('Entrate'), findsOneWidget);
    expect(find.text('Ripristina predefiniti'), findsOneWidget);
  });

  manageTest('a cell draws the icon in the ink, never the stored colour', (
    tester,
  ) async {
    await pumpManage(tester, screen: const CategoriesScreen(), seed: _seed);

    final icon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(CategoryKeys.cell('id_Dining')),
        matching: find.byType(Icon),
      ),
    );
    expect(icon.icon, Icons.restaurant);
    expect(icon.color, StrumentoTokens.light.ink);
  });

  manageTest('a cell opens the editor on that category', (tester) async {
    await pumpManage(tester, screen: const CategoriesScreen(), seed: _seed);

    await tester.tap(find.byKey(CategoryKeys.cell('id_Dining')));
    await tester.pumpAndSettle();

    expect(find.byType(CategoryEditorScreen), findsOneWidget);
    expect(find.text('Edit category'), findsOneWidget);
  });

  manageTest('the plus opens an empty editor on the segment in view', (
    tester,
  ) async {
    await pumpManage(tester, screen: const CategoriesScreen(), seed: _seed);

    await tester.tap(find.byKey(InstrumentSegments.hitKey('income')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(CategoryKeys.add));
    await tester.pumpAndSettle();

    expect(find.text('New category'), findsWidgets);
    // income, since that is what the grid was showing
    final seg = tester.widget<InstrumentSegments<String>>(
      find.byType(InstrumentSegments<String>),
    );
    expect(seg.value, 'income');
  });

  manageTest('a kind with no category says so instead of a blank sheet', (
    tester,
  ) async {
    await pumpManage(
      tester,
      screen: const CategoriesScreen(),
      seed: (f) async => f.addCategory(_cat('Home', 'expense')),
    );

    await tester.tap(find.byKey(InstrumentSegments.hitKey('income')));
    await tester.pumpAndSettle();

    expect(find.text('No categories yet'), findsOneWidget);
    expect(find.byKey(CategoryKeys.restore), findsOneWidget);
  });

  manageTest('nothing on the grid deletes a category', (tester) async {
    await pumpManage(tester, screen: const CategoriesScreen(), seed: _seed);

    expect(find.byType(Dismissible), findsNothing);
  });

  manageTest('Restore defaults asks first; with nothing deleted it says so', (
    tester,
  ) async {
    await pumpManage(tester, screen: const CategoriesScreen(), seed: _seed);

    await tester.tap(find.byKey(CategoryKeys.restore));
    await tester.pumpAndSettle();
    expect(find.byType(ConfirmSheet), findsOneWidget);
    await tester.tap(find.text('Restore').last);
    await tester.pumpAndSettle();

    expect(find.byType(ConfirmSheet), findsNothing);
    expect(find.text('Nothing to restore'), findsOneWidget);
  });

  manageTest('Restore defaults then Cancel changes nothing', (tester) async {
    await pumpManage(tester, screen: const CategoriesScreen(), seed: _seed);

    await tester.tap(find.byKey(CategoryKeys.restore));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Nothing to restore'), findsNothing);
  });

  manageTest('no category at all: a word and a way to create the first', (
    tester,
  ) async {
    await pumpManage(
      tester,
      screen: const CategoriesScreen(),
      overrides: [
        categoriesProvider.overrideWith((ref) => Stream.value(const [])),
      ],
    );

    expect(find.text('No categories yet'), findsOneWidget);
    await tester.tap(find.text('Create your first category'));
    await tester.pumpAndSettle();
    expect(find.text('New category'), findsWidgets);
  });
}
