import 'dart:ui' show SemanticsFlag;

import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Widget child, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      theme: AppTheme.buildTheme(brightness: brightness),
      home: Scaffold(body: Center(child: child)),
    );

/// The switch of the boards: amber when on, the groove's grey when off, the knob
/// on the side it answers.
void main() {
  Color groove(WidgetTester tester) =>
      (tester
                  .widget<AnimatedContainer>(
                    find.byKey(InstrumentSwitch.faceKey),
                  )
                  .decoration
              as BoxDecoration)
          .color!;

  testWidgets('on it is amber with the knob at the right', (tester) async {
    await tester.pumpWidget(
      host(InstrumentSwitch(value: true, onChanged: (_) {}, label: 'Aliquota')),
    );
    await tester.pumpAndSettle();

    expect(groove(tester), StrumentoTokens.light.amber);
    final face = tester.getRect(find.byKey(InstrumentSwitch.faceKey));
    final knob = tester.getRect(find.byKey(InstrumentSwitch.knobKey));
    expect(face.size, const Size(52, 30));
    expect(knob.size, const Size(22, 22));
    expect(face.right - knob.right, 4);
  });

  testWidgets('off it is the groove with the knob at the left', (tester) async {
    await tester.pumpWidget(
      host(
        InstrumentSwitch(value: false, onChanged: (_) {}, label: 'Aliquota'),
      ),
    );
    await tester.pumpAndSettle();

    expect(groove(tester), StrumentoTokens.light.track);
    final face = tester.getRect(find.byKey(InstrumentSwitch.faceKey));
    final knob = tester.getRect(find.byKey(InstrumentSwitch.knobKey));
    expect(knob.left - face.left, 4);
  });

  testWidgets('a touch asks for the other state', (tester) async {
    bool? asked;
    await tester.pumpWidget(
      host(
        InstrumentSwitch(value: false, onChanged: (v) => asked = v, label: 'A'),
      ),
    );

    await tester.tap(find.byKey(InstrumentSwitch.faceKey));

    expect(asked, isTrue);
  });

  testWidgets('a screen reader hears its label and its state', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(InstrumentSwitch(value: true, onChanged: (_) {}, label: 'Aliquota')),
    );

    final semantics = tester.getSemantics(find.byType(InstrumentSwitch));
    expect(semantics.label, 'Aliquota');
    // ignore: deprecated_member_use
    expect(semantics.hasFlag(SemanticsFlag.isToggled), isTrue);
    handle.dispose();
  });

  testWidgets('without a callback it is a picture: no touch, no semantics', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const InstrumentSwitch(value: true, onChanged: null)),
    );

    await tester.tap(find.byKey(InstrumentSwitch.faceKey));
    expect(tester.takeException(), isNull);
    expect(find.byType(GestureDetector), findsNothing);
    expect(
      find.byType(Semantics).evaluate().where((e) {
        final w = e.widget as Semantics;
        return w.properties.toggled != null;
      }),
      isEmpty,
      reason: 'a picture says nothing to a screen reader',
    );
  });

  testWidgets('a finger has 48 to touch, the groove being 30', (tester) async {
    bool? asked;
    await tester.pumpWidget(
      host(InstrumentSwitch(value: false, onChanged: (v) => asked = v)),
    );

    expect(tester.getSize(find.byKey(InstrumentSwitch.faceKey)).height, 30);
    final box = tester.getRect(find.byType(InstrumentSwitch));
    expect(box.height, greaterThanOrEqualTo(48));

    // a touch just above the groove, inside the 48, still asks
    final groove = tester.getRect(find.byKey(InstrumentSwitch.faceKey));
    await tester.tapAt(groove.topCenter - const Offset(0, 6));
    expect(asked, isTrue);
  });

  testWidgets('dark: the same amber, the dark theme\'s own groove off', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        InstrumentSwitch(value: false, onChanged: (_) {}, label: 'A'),
        brightness: Brightness.dark,
      ),
    );
    await tester.pumpAndSettle();

    expect(groove(tester), StrumentoTokens.dark.track);
  });
}
