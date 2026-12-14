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
}
