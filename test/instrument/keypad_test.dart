import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/widgets/instrument/keypad.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/load_geist.dart';

/// The calculator keypad of Aggiungi: it reports keys and nothing else, and its
/// keys are the board's (54 high, Salva two keys tall, 0 two wide).
void main() {
  setUpAll(loadGeist);

  final keys = <String>[];
  var scans = 0;
  var saves = 0;

  Future<void> pump(
    WidgetTester tester, {
    bool scanOn = true,
    bool showScan = true,
    String? scanText,
    bool saveOn = true,
    String decimal = ',',
  }) async {
    keys.clear();
    scans = 0;
    saves = 0;
    tester.view
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.buildTheme(brightness: Brightness.light),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(14),
            child: Keypad(
              decimal: decimal,
              onKey: keys.add,
              showScan: showScan,
              scanText: scanText,
              onScan: scanOn ? () => scans++ : null,
              onSave: saveOn ? () => saves++ : null,
              saveLabel: 'Salva',
              scanLabel: 'Scansiona',
              backLabel: 'Cancella',
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('reports the digits, the decimal separator and back', (
    tester,
  ) async {
    await pump(tester);

    for (final k in ['7', '0', '.', 'back', '3']) {
      await tester.tap(find.byKey(Keypad.keyOf(k)));
    }

    expect(keys, ['7', '0', '.', 'back', '3']);
  });

  testWidgets(
    'the decimal key shows the separator of the language, and reports a dot',
    (tester) async {
      await pump(tester, decimal: '.');

      expect(find.text('.'), findsOneWidget);
      await tester.tap(find.text('.'));
      expect(keys, ['.']);
    },
  );

  testWidgets('a screen that cannot scan has no scan key, the rest stays', (
    tester,
  ) async {
    await pump(tester);
    final six = tester.getRect(find.byKey(Keypad.keyOf('6')));
    await pump(tester, showScan: false);

    expect(find.byKey(Keypad.keyOf('scan')), findsNothing);
    // The grid does not shift: the slot is empty, 6 and Salva stay where they were.
    expect(tester.getRect(find.byKey(Keypad.keyOf('6'))), six);
    await tester.tap(find.byKey(Keypad.keyOf('save')));
    expect(saves, 1);
  });

  // The inbox's foreign-currency draft has no use for a scanner: the slot
  // says what the key does there (the board's "Ignora").
  testWidgets('a word in the scan slot replaces the icon and keeps the key', (
    tester,
  ) async {
    await pump(tester, scanText: 'Ignora');

    expect(
      find.descendant(
        of: find.byKey(Keypad.keyOf('scan')),
        matching: find.text('Ignora'),
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.document_scanner_outlined), findsNothing);
    await tester.tap(find.byKey(Keypad.keyOf('scan')));
    expect(scans, 1);
  });

  testWidgets('scan and save are their own keys', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(Keypad.keyOf('scan')));
    await tester.tap(find.byKey(Keypad.keyOf('save')));

    expect((scans, saves), (1, 1));
    expect(keys, isEmpty);
  });

  testWidgets('a key that is off does nothing', (tester) async {
    await pump(tester, scanOn: false, saveOn: false);

    await tester.tap(find.byKey(Keypad.keyOf('scan')));
    await tester.tap(find.byKey(Keypad.keyOf('save')));

    expect((scans, saves), (0, 0));
  });

  testWidgets(
    'the keys are the board\'s: 54 high, Salva two tall, 0 two wide',
    (tester) async {
      await pump(tester);
      final seven = tester.getSize(find.byKey(Keypad.keyOf('7')));
      final one = tester.getSize(find.byKey(Keypad.keyOf('1')));

      expect(seven.height, 54);
      expect(
        tester.getSize(find.byKey(Keypad.keyOf('save'))).height,
        54 * 2 + 8,
      );
      expect(
        tester.getSize(find.byKey(Keypad.keyOf('0'))).width,
        closeTo(one.width * 2 + 8, 0.01),
      );
      expect(
        tester.getSize(find.byKey(Keypad.keyOf('save'))).width,
        closeTo(seven.width, 0.01),
      );
    },
  );

  testWidgets('every key can be read by a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);

    for (final label in ['7', 'Cancella', 'Scansiona', 'Salva', ',', '0']) {
      expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
    }
    semantics.dispose();
  });
}
