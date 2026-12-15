import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/instrument/tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/load_geist.dart';

Widget host(Widget child, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      theme: AppTheme.buildTheme(brightness: brightness),
      home: Scaffold(
        body: Center(child: SizedBox(width: 330, child: child)),
      ),
    );

/// The display is one figure per screen; the lamp is lit only when the figure
/// needs a decision. The tile is a field of a module.
void main() {
  setUpAll(loadGeist);

  group('InstrumentDisplay', () {
    testWidgets(
      'a figure at rest: its label, the figure, and a lamp that is out',
      (tester) async {
        await tester.pumpWidget(
          host(const InstrumentDisplay(label: 'A riposo', figure: '54,20')),
        );

        expect(find.text('A riposo'), findsOneWidget);
        expect(find.text('54,20'), findsOneWidget);
        expect(
          find.byWidgetPredicate((w) => w is Lamp && !w.on),
          findsOneWidget,
        );
      },
    );

    testWidgets('lamp lit when it needs a decision', (tester) async {
      await tester.pumpWidget(
        host(
          const InstrumentDisplay(
            label: 'Da decidere',
            figure: '60,00',
            lamp: true,
          ),
        ),
      );

      expect(find.byWidgetPredicate((w) => w is Lamp && w.on), findsOneWidget);
    });

    testWidgets(
      'while it is being typed it carries the amber caret, otherwise none',
      (tester) async {
        await tester.pumpWidget(
          host(const InstrumentDisplay(label: 'Importo', figure: '54,20')),
        );
        expect(find.byKey(InstrumentDisplay.caretKey), findsNothing);

        await tester.pumpWidget(
          host(
            const InstrumentDisplay(
              label: 'Importo',
              figure: '54,20',
              editing: true,
            ),
          ),
        );
        final caret = tester.widget<ColoredBox>(
          find.byKey(InstrumentDisplay.caretKey),
        );
        expect(caret.color, StrumentoTokens.light.amber);
      },
    );

    testWidgets('with no data it shows dashes, never a zero', (tester) async {
      await tester.pumpWidget(host(const InstrumentDisplay(label: 'Saldo')));

      expect(find.text('Saldo'), findsOneWidget);
      expect(find.text('––,––'), findsOneWidget);
      expect(find.text('0'), findsNothing);
    });

    testWidgets('a unit, a caption and a footer sit around the figure', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const InstrumentDisplay(
            label: 'Anteprima',
            figure: '1.216',
            unit: '€',
            caption: 'liberi a dicembre',
            footer: Text('scala'),
          ),
        ),
      );

      for (final text in [
        'Anteprima',
        '1.216',
        '€',
        'liberi a dicembre',
        'scala',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('a screen reader hears the label and the figure as one thing', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const InstrumentDisplay(
            label: 'Da decidere',
            figure: '60,00',
            unit: '€',
          ),
        ),
      );

      final label = tester.getSemantics(find.byType(InstrumentDisplay)).label;
      expect(label, contains('Da decidere'));
      expect(label, contains('60,00'));
    });

    testWidgets('dark: the figure sits on the dark screen', (tester) async {
      await tester.pumpWidget(
        host(
          const InstrumentDisplay(label: 'A riposo', figure: '54,20'),
          brightness: Brightness.dark,
        ),
      );
      await tester.pumpAndSettle();

      final face = tester.widget<DecoratedBox>(
        find.byKey(InstrumentDisplay.faceKey),
      );
      expect(
        (face.decoration as BoxDecoration).color,
        StrumentoTokens.dark.screen,
      );
    });
  });

  group('InstrumentTile', () {
    BoxDecoration face(WidgetTester tester) =>
        tester
                .widget<DecoratedBox>(find.byKey(InstrumentTile.faceKey))
                .decoration
            as BoxDecoration;

    testWidgets('shows its label and value, and opens its panel when touched', (
      tester,
    ) async {
      var opened = 0;
      await tester.pumpWidget(
        host(
          InstrumentTile(
            label: 'Categoria',
            value: 'Alimentari',
            onPressed: () => opened++,
          ),
        ),
      );

      expect(find.text('Categoria'), findsOneWidget);
      expect(find.text('Alimentari'), findsOneWidget);
      await tester.tap(find.text('Alimentari'));
      expect(opened, 1);
    });

    testWidgets('chosen: outlined in ink; at rest: no outline', (tester) async {
      await tester.pumpWidget(
        host(
          InstrumentTile(
            label: 'Categoria',
            value: 'Alimentari',
            onPressed: () {},
          ),
        ),
      );
      expect(face(tester).border, isNull);

      await tester.pumpWidget(
        host(
          InstrumentTile(
            label: 'Categoria',
            value: 'Alimentari',
            onPressed: () {},
            chosen: true,
          ),
        ),
      );
      expect(
        (face(tester).border as Border).top.color,
        StrumentoTokens.light.ink,
      );
    });

    // "Categoria, suggerita" beside the category's disc does not fit a half-width
    // tile at the phone's size: the label gives way, the disc does not.
    testWidgets('a label too long for its tile is cut, not overflowed', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.buildTheme(brightness: Brightness.light),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 141,
                child: InstrumentTile(
                  label: 'Categoria, suggerita',
                  value: 'Alimentari',
                  height: 100,
                  adornment: const SizedBox.square(dimension: 32),
                  onPressed: () {},
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('sinks while it is held', (tester) async {
      await tester.pumpWidget(
        host(
          InstrumentTile(
            label: 'Categoria',
            value: 'Alimentari',
            onPressed: () {},
          ),
        ),
      );
      final rest = tester.getRect(find.byKey(InstrumentTile.faceKey));

      final finger = await tester.startGesture(
        tester.getCenter(find.byKey(InstrumentTile.faceKey)),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byKey(InstrumentTile.faceKey)).left,
        greaterThan(rest.left),
      );

      await finger.up();
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(InstrumentTile.faceKey)), rest);
    });

    testWidgets('not available: faded and does not answer a tap', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(const InstrumentTile(label: 'Rata', value: 'No')),
      );

      expect(
        tester.widget<Opacity>(find.byType(Opacity).first).opacity,
        lessThan(1),
      );
      await tester.tap(find.text('No'));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'error: says what to do in the lamp colour, instead of the value',
      (tester) async {
        await tester.pumpWidget(
          host(
            InstrumentTile(
              label: 'Importo',
              value: '',
              error: 'Scrivi un importo',
              onPressed: () {},
            ),
          ),
        );

        final message = tester.widget<Text>(find.text('Scrivi un importo'));
        expect(message.style?.color, StrumentoTokens.light.lampText);
        expect(
          (face(tester).border as Border).top.color,
          StrumentoTokens.light.lamp,
        );
      },
    );
  });
}
