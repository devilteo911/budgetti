import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/load_geist.dart';

Widget host(Widget child, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      theme: AppTheme.buildTheme(brightness: brightness),
      home: Scaffold(
        body: Center(child: SizedBox(width: 160, child: child)),
      ),
    );

/// The bar button: amber for the one thing that adds or saves, grey for the
/// alternative, dark with a lamp for what cannot be undone.
void main() {
  setUpAll(loadGeist);

  Color face(WidgetTester tester) =>
      ((tester.widget<DecoratedBox>(find.byKey(BarButton.faceKey))).decoration
              as BoxDecoration)
          .color!;

  testWidgets('shows its label and runs its action', (tester) async {
    var saved = 0;
    await tester.pumpWidget(
      host(BarButton(label: 'Salva', onPressed: () => saved++)),
    );

    expect(find.text('Salva'), findsOneWidget);
    await tester.tap(find.text('Salva'));
    expect(saved, 1);
  });

  testWidgets('a label too long for the button shrinks instead of being cut', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        BarButton(
          label: 'Rinuncia a tutto il resto',
          wide: true,
          onPressed: () {},
        ),
      ),
    );

    final button = tester.getRect(find.byKey(BarButton.faceKey));
    final label = tester.getRect(find.text('Rinuncia a tutto il resto'));
    // Whole, between the 24 px of padding, whatever the width the button has.
    expect(label.width, lessThanOrEqualTo(button.width - 48 + 0.5));
    expect(label.left, greaterThanOrEqualTo(button.left + 24 - 0.5));
    final text = tester.widget<Text>(find.text('Rinuncia a tutto il resto'));
    expect(text.overflow, isNot(TextOverflow.ellipsis));
  });

  testWidgets('the action is the amber key, in light and dark', (tester) async {
    await tester.pumpWidget(host(BarButton(label: 'Salva', onPressed: () {})));
    expect(face(tester), StrumentoTokens.light.amber);

    await tester.pumpWidget(
      host(
        BarButton(label: 'Salva', onPressed: () {}),
        brightness: Brightness.dark,
      ),
    );
    await tester.pumpAndSettle();
    expect(face(tester), StrumentoTokens.dark.amber);
  });

  testWidgets('the alternative is grey and has no lamp', (tester) async {
    await tester.pumpWidget(
      host(
        BarButton(
          label: 'Annulla',
          tone: BarButtonTone.secondary,
          onPressed: () {},
        ),
      ),
    );

    expect(face(tester), StrumentoTokens.light.tile);
    expect(find.byType(Lamp), findsNothing);
  });

  testWidgets(
    'on the sheet the alternative is the sheet\'s own step, in both themes',
    (tester) async {
      for (final (brightness, tokens) in [
        (Brightness.light, StrumentoTokens.light),
        (Brightness.dark, StrumentoTokens.dark),
      ]) {
        await tester.pumpWidget(
          host(
            BarButton(
              label: 'Annulla',
              tone: BarButtonTone.secondary,
              onSheet: true,
              onPressed: () {},
            ),
            brightness: brightness,
          ),
        );
        await tester.pumpAndSettle();

        expect(face(tester), tokens.sheetTile);
        if (brightness == Brightness.light) {
          // white sheet, the ink a seventh of the way in: the board's (241, 241, 241)
          final c = face(tester);
          expect([
            (c.r * 255).round(),
            (c.g * 255).round(),
            (c.b * 255).round(),
          ], everyElement(inInclusiveRange(237, 242)));
        }
        if (brightness == Brightness.dark) {
          // the board's chip on the dark sheet reads (57, 57, 59)
          final c = face(tester);
          expect([
            (c.r * 255).round(),
            (c.g * 255).round(),
            (c.b * 255).round(),
          ], everyElement(inInclusiveRange(54, 59)));
        }
        // and it stands off the sheet it is on
        expect(face(tester), isNot(tokens.sheet));
      }
    },
  );

  testWidgets('what cannot be undone is dark and carries a lit lamp', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        BarButton(
          label: 'Elimina',
          tone: BarButtonTone.irreversible,
          onPressed: () {},
        ),
      ),
    );

    expect(face(tester), StrumentoTokens.light.keyFace);
    expect(find.byWidgetPredicate((w) => w is Lamp && w.on), findsOneWidget);
    expect(find.text('Elimina'), findsOneWidget);
  });

  testWidgets('unavailable: faded, and a tap does nothing', (tester) async {
    await tester.pumpWidget(host(const BarButton(label: 'Salva')));

    expect(
      tester.widget<Opacity>(find.byType(Opacity).first).opacity,
      lessThan(1),
    );
    await tester.tap(find.text('Salva'));
    expect(tester.takeException(), isNull);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Salva')),
      isNot(containsSemantics(hasTapAction: true)),
    );
  });

  testWidgets('sinks while it is held', (tester) async {
    await tester.pumpWidget(host(BarButton(label: 'Salva', onPressed: () {})));
    final rest = tester.getRect(find.byKey(BarButton.faceKey));

    final finger = await tester.startGesture(
      tester.getCenter(find.byKey(BarButton.faceKey)),
    );
    await tester.pumpAndSettle();
    final held = tester.getRect(find.byKey(BarButton.faceKey));
    expect(held.top, greaterThan(rest.top));

    await finger.up();
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(BarButton.faceKey)), rest);
  });

  testWidgets(
    'in progress: ticks instead of the label, still named, and not pressable',
    (tester) async {
      var saved = 0;
      await tester.pumpWidget(
        host(BarButton(label: 'Salva', busy: true, onPressed: () => saved++)),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Salva'), findsNothing);
      expect(find.bySemanticsLabel('Salva'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Salva'));
      expect(saved, 0);
    },
  );

  testWidgets('the touch area is at least 48 high', (tester) async {
    await tester.pumpWidget(host(BarButton(label: 'Salva', onPressed: () {})));
    expect(
      tester.getSize(find.byType(BarButton)).height,
      greaterThanOrEqualTo(48),
    );
  });

  testWidgets(
    'wide fills the width it is given and stands taller, as on the sheets',
    (tester) async {
      await tester.pumpWidget(
        host(BarButton(label: 'Salva', wide: true, onPressed: () {})),
      );
      expect(
        tester.getSize(find.byKey(BarButton.faceKey)),
        const Size(160, 53),
      );

      // the alternative has no edge: its face is the whole 56
      await tester.pumpWidget(
        host(
          BarButton(
            label: 'Annulla',
            tone: BarButtonTone.secondary,
            wide: true,
            onPressed: () {},
          ),
        ),
      );
      expect(
        tester.getSize(find.byKey(BarButton.faceKey)),
        const Size(160, 56),
      );

      await tester.pumpWidget(
        host(
          BarButton(
            label: 'Elimina',
            tone: BarButtonTone.irreversible,
            wide: true,
            onPressed: () {},
          ),
        ),
      );
      expect(
        tester.getSize(find.byKey(BarButton.faceKey)),
        const Size(160, 56),
      );

      await tester.pumpWidget(
        host(BarButton(label: 'Salva', onPressed: () {})),
      );
      expect(tester.getSize(find.byKey(BarButton.faceKey)).height, 46);
    },
  );
}
