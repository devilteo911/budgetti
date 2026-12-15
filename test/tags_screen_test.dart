import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/finance_service.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/confirm_sheet.dart';
import 'package:budgetti/features/settings/tags_screen.dart';
import 'package:budgetti/models/tag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/load_geist.dart';
import 'fixtures/manage_pump.dart';

Tag _tag(String name) =>
    Tag(id: 'tag_$name', userId: 'u', name: name, colorHex: 0xFF9C27B0);

Future<void> _seed(FinanceService f) async {
  for (final n in ['holiday', 'work', 'new home']) {
    await f.addTag(_tag(n));
  }
}

/// *Tag* (KitImpostazioni.png): the list, and the sheet that creates a tag or
/// renames one. No colour to choose and none drawn (ADR 0002); the trash key asks
/// before it deletes.
void main() {
  setUpAll(() async {
    ensureSqlite();
    await loadGeist();
  });

  Future<List<Tag>> stored(FinanceService finance) => finance.getTags();

  manageTest('the list: a row a tag, the icon in the ink', (tester) async {
    await pumpManage(tester, screen: const TagsScreen(), seed: _seed);

    expect(find.text('Tags'), findsOneWidget);
    for (final n in ['holiday', 'work', 'new home']) {
      expect(find.text(n), findsOneWidget);
    }
    final icon = tester.widget<Icon>(
      find.descendant(
        of: find.byKey(TagKeys.row('tag_work')),
        matching: find.byIcon(Icons.sell_outlined),
      ),
    );
    expect(icon.color, StrumentoTokens.light.ink);
  });

  manageTest('a failed save is said in a toast and the sheet stays', (
    tester,
  ) async {
    await pumpManage(
      tester,
      screen: const TagsScreen(),
      seed: _seed,
      failing: true,
    );

    await tester.tap(find.byKey(TagKeys.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(TagSheetKeys.name), 'trips');
    await tester.pump();
    await tester.tap(find.byKey(TagSheetKeys.save));
    await tester.pumpAndSettle();

    expect(
      find.text('Error: Something went wrong. Try again.'),
      findsOneWidget,
    );
    expect(find.byKey(TagSheetKeys.save), findsOneWidget);
  });

  manageTest('in Italian: the board\'s words', (tester) async {
    await pumpManage(
      tester,
      screen: const TagsScreen(),
      seed: _seed,
      locale: const Locale('it'),
    );

    expect(find.text('Tag'), findsOneWidget);
    await tester.tap(find.byKey(TagKeys.add));
    await tester.pumpAndSettle();
    expect(find.text('Nuovo tag'), findsOneWidget);
    expect(find.text('Nome tag'), findsOneWidget);
    expect(find.text('Crea tag'), findsOneWidget);
  });

  manageTest('the plus opens the sheet; Create tag writes and closes it', (
    tester,
  ) async {
    final h = await pumpManage(tester, screen: const TagsScreen(), seed: _seed);

    await tester.tap(find.byKey(TagKeys.add));
    await tester.pumpAndSettle();
    expect(find.text('New tag'), findsOneWidget);
    await tester.enterText(find.byKey(TagSheetKeys.name), '  concerts ');
    await tester.pump();
    await tester.tap(find.byKey(TagSheetKeys.save));
    await tester.pumpAndSettle();

    expect(find.text('New tag'), findsNothing);
    expect(find.text('concerts'), findsOneWidget);
    expect((await stored(h.finance)).map((t) => t.name), contains('concerts'));
  });

  manageTest('no name: the tile says so and nothing is written', (
    tester,
  ) async {
    final h = await pumpManage(tester, screen: const TagsScreen(), seed: _seed);

    await tester.tap(find.byKey(TagKeys.add));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(TagSheetKeys.save));
    await tester.pumpAndSettle();

    expect(find.text('Enter a name.'), findsOneWidget);
    expect(find.text('New tag'), findsOneWidget);
    expect(await stored(h.finance), hasLength(3));
  });

  manageTest('a row opens the sheet on that tag; Update tag renames it', (
    tester,
  ) async {
    final h = await pumpManage(tester, screen: const TagsScreen(), seed: _seed);

    await tester.tap(find.byKey(TagKeys.row('tag_work')));
    await tester.pumpAndSettle();
    expect(find.text('Edit tag'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byKey(TagSheetKeys.name)).controller!.text,
      'work',
    );
    await tester.enterText(find.byKey(TagSheetKeys.name), 'job');
    await tester.pump();
    await tester.tap(find.byKey(TagSheetKeys.save));
    await tester.pumpAndSettle();

    final tags = await stored(h.finance);
    expect(tags.map((t) => t.name), contains('job'));
    expect(tags.map((t) => t.name), isNot(contains('work')));
    // the colour the tag had is not asked for, and not lost
    expect(tags.singleWhere((t) => t.id == 'tag_work').colorHex, 0xFF9C27B0);
  });

  manageTest('the trash key asks first; confirming deletes the tag', (
    tester,
  ) async {
    final h = await pumpManage(tester, screen: const TagsScreen(), seed: _seed);

    await tester.tap(find.byKey(TagKeys.delete('tag_work')));
    await tester.pumpAndSettle();
    expect(find.byType(ConfirmSheet), findsOneWidget);
    expect(find.text('Delete tag?'), findsOneWidget);
    expect(
      find.text("Are you sure you want to delete 'work'?"),
      findsOneWidget,
    );
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();

    expect(find.text('work'), findsNothing);
    expect(
      (await stored(h.finance)).map((t) => t.name),
      isNot(contains('work')),
    );
  });

  manageTest('the trash key then Cancel keeps the tag', (tester) async {
    final h = await pumpManage(tester, screen: const TagsScreen(), seed: _seed);

    await tester.tap(find.byKey(TagKeys.delete('tag_work')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('work'), findsOneWidget);
    expect(await stored(h.finance), hasLength(3));
  });

  manageTest('leaving the sheet with a typed change asks first', (
    tester,
  ) async {
    await pumpManage(tester, screen: const TagsScreen(), seed: _seed);

    await tester.tap(find.byKey(TagKeys.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(TagSheetKeys.name), 'x');
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(ConfirmSheet), findsOneWidget);
    expect(find.text('Discard changes?'), findsOneWidget);
  });

  manageTest('leaving an untouched sheet closes it at once', (tester) async {
    await pumpManage(tester, screen: const TagsScreen(), seed: _seed);

    await tester.tap(find.byKey(TagKeys.add));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('New tag'), findsNothing);
    expect(find.byType(ConfirmSheet), findsNothing);
  });

  manageTest('Restore defaults asks first; with nothing deleted it says so', (
    tester,
  ) async {
    await pumpManage(tester, screen: const TagsScreen(), seed: _seed);

    await tester.tap(find.byKey(TagKeys.restore));
    await tester.pumpAndSettle();
    expect(find.byType(ConfirmSheet), findsOneWidget);
    await tester.tap(find.text('Restore').last);
    await tester.pumpAndSettle();

    expect(find.text('Nothing to restore'), findsOneWidget);
  });

  manageTest('no tag at all: a word and a way to add one', (tester) async {
    await pumpManage(
      tester,
      screen: const TagsScreen(),
      overrides: [tagsProvider.overrideWith((ref) => Stream.value(const []))],
    );

    expect(find.text('No tags yet'), findsOneWidget);
  });
}
