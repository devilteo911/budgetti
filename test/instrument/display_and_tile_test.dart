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

    testWidgets(
      'smallCents draws the cents smaller, in either language, and leaves a whole figure alone',
      (tester) async {
        double? centsSize(String figure) {
          final text = tester.widget<Text>(find.text(figure));
          final span = text.textSpan;
          return span is! TextSpan || span.children == null
              ? null
              : (span.children!.last as TextSpan).style?.fontSize;
        }

        for (final (figure, size) in [
          ('12.480,32', 28.0),
          ('12,480.32', 28.0),
          ('480', null),
          ('12.480', null),
          ('1,240', null),
        ]) {
          await tester.pumpWidget(
            host(
              InstrumentDisplay(
                label: 'Saldo',
                figure: figure,
                figureStyle: StrumentoText.figure,
                smallCents: true,
              ),
            ),
          );
          expect(centsSize(figure), size, reason: figure);
        }
        // no figure is the dashes, whole
        await tester.pumpWidget(
          host(const InstrumentDisplay(label: 'Saldo', smallCents: true)),
        );
        expect(centsSize('––,––'), isNull);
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

    testWidgets('a level tile is its own height, and grows with the text size', (
      tester,
    ) async {
      Widget tile(double scale) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: host(
          InstrumentTile(
            label: 'Valuta',
            value: 'Euro (EUR)',
            height: 66,
            onPressed: () {},
          ),
        ),
      );

      await tester.pumpWidget(tile(1));
      expect(tester.getSize(find.byKey(InstrumentTile.faceKey)).height, 66);

      // a fixed height would cut the value off at a large font
      await tester.pumpWidget(tile(2));
      expect(tester.getSize(find.byKey(InstrumentTile.faceKey)).height, 132);
      expect(tester.takeException(), isNull);

      // smaller text does not shrink what the board measures
      await tester.pumpWidget(tile(0.8));
      expect(tester.getSize(find.byKey(InstrumentTile.faceKey)).height, 66);
    });

    testWidgets('a caption stands under the value, in the soft colour', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          InstrumentTile(
            label: 'Coefficiente',
            value: '67%',
            caption: 'ministeriale',
            height: 90,
            onPressed: () {},
          ),
        ),
      );

      expect(find.text('67%'), findsOneWidget);
      final caption = tester.widget<Text>(find.text('ministeriale'));
      expect(caption.style?.color, StrumentoTokens.light.soft);
      expect(
        tester.getTopLeft(find.text('ministeriale')).dy,
        greaterThan(tester.getBottomLeft(find.text('67%')).dy - 1),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a placeholder value is soft, a real one is ink', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          InstrumentTile(
            label: 'Nome della cassa',
            value: 'Facoltativo',
            placeholder: true,
            onPressed: () {},
          ),
        ),
      );
      expect(
        tester.widget<Text>(find.text('Facoltativo')).style?.color,
        StrumentoTokens.light.soft,
      );

      await tester.pumpWidget(
        host(
          InstrumentTile(
            label: 'Nome della cassa',
            value: 'Cassa Test',
            onPressed: () {},
          ),
        ),
      );
      expect(
        tester.widget<Text>(find.text('Cassa Test')).style?.color,
        StrumentoTokens.light.ink,
      );
    });

    testWidgets('flagged: the lamp outline, the value untouched', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          InstrumentTile(
            label: 'Codice ATECO',
            value: '62',
            flagged: true,
            onPressed: () {},
          ),
        ),
      );

      expect(find.text('62'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('62')).style?.color,
        StrumentoTokens.light.ink,
      );
      expect(
        (face(tester).border as Border).top.color,
        StrumentoTokens.light.lamp,
      );
    });
  });

  group('InstrumentDisplay caption alert', () {
    testWidgets('says what to correct in the lamp colour', (tester) async {
      await tester.pumpWidget(
        host(
          const InstrumentDisplay(
            label: 'Importo',
            figure: '12',
            caption: 'Scrivi un importo',
            captionAlert: true,
          ),
        ),
      );

      expect(
        tester.widget<Text>(find.text('Scrivi un importo')).style?.color,
        StrumentoTokens.light.lampText,
      );
    });

    testWidgets('an ordinary caption stays soft', (tester) async {
      await tester.pumpWidget(
        host(
          const InstrumentDisplay(
            label: 'Importo',
            figure: '12',
            caption: 'liberi a dicembre',
          ),
        ),
      );

      expect(
        tester.widget<Text>(find.text('liberi a dicembre')).style?.color,
        StrumentoTokens.light.soft,
      );
    });
  });

  group('what the import preview asked of the kit', () {
    testWidgets('tightFigure takes the room under the digits: a shorter face', (
      tester,
    ) async {
      Future<double> faceHeight({required bool tight}) async {
        await tester.pumpWidget(
          host(
            InstrumentDisplay(
              label: 'Trovate nel file',
              figure: '23',
              figureStyle: StrumentoText.figureBoard,
              tightFigure: tight,
              caption: 'Totale',
            ),
          ),
        );
        return tester.getSize(find.byKey(InstrumentDisplay.faceKey)).height;
      }

      expect(
        await faceHeight(tight: true),
        lessThan(await faceHeight(tight: false)),
      );
    });

    testWidgets('a trailing mark is drawn and the tile still answers a tap', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        host(
          InstrumentTile(
            label: 'Importa nel conto',
            value: 'Widiba',
            height: 66,
            onPressed: () => taps++,
            trailing: const Icon(Icons.chevron_right, key: Key('mark')),
          ),
        ),
      );

      expect(find.byKey(const Key('mark')), findsOneWidget);
      await tester.tap(find.byKey(const Key('mark')));
      expect(taps, 1);
    });
  });
}
