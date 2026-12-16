import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Widget child, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      theme: AppTheme.buildTheme(brightness: brightness),
      home: Scaffold(body: Center(child: child)),
    );

/// The lamp of a key or a display: lit only when something needs a decision.
void main() {
  Color lampColour(WidgetTester tester) {
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(Lamp),
        matching: find.byType(DecoratedBox),
      ),
    );
    return (box.decoration as BoxDecoration).color!;
  }

  group('Lamp', () {
    testWidgets('lit it is the orange lamp, in light and dark', (tester) async {
      await tester.pumpWidget(host(const Lamp(on: true)));
      expect(lampColour(tester), StrumentoTokens.light.lamp);

      await tester.pumpWidget(
        host(const Lamp(on: true), brightness: Brightness.dark),
      );
      await tester.pump(const Duration(seconds: 1)); // the theme animates
      expect(lampColour(tester), StrumentoTokens.dark.lamp);
    });

    testWidgets('out it is a pale dot, never orange', (tester) async {
      await tester.pumpWidget(host(const Lamp(on: false)));
      expect(
        lampColour(tester),
        StrumentoTokens.light.soft.withValues(alpha: 0.3),
      );
    });
  });

  group('RoundKey', () {
    testWidgets('on the sheet a light key takes the sheet\'s step, on the body the tile\'s', (
      tester,
    ) async {
      Color face() {
        final box = tester.widget<DecoratedBox>(
          find.descendant(
            of: find.byKey(RoundKey.faceKey),
            matching: find.byType(DecoratedBox),
          ),
        );
        return (box.decoration as BoxDecoration).color!;
      }

      for (final (brightness, tokens) in [
        (Brightness.light, StrumentoTokens.light),
        (Brightness.dark, StrumentoTokens.dark),
      ]) {
        await tester.pumpWidget(
          host(
            RoundKey(
              icon: Icons.check,
              label: 'Segna pagata',
              tone: RoundKeyTone.light,
              onSheet: true,
              onPressed: () {},
            ),
            brightness: brightness,
          ),
        );
        await tester.pumpAndSettle();
        expect(face(), tokens.sheetTile);

        await tester.pumpWidget(
          host(
            RoundKey(
              icon: Icons.check,
              label: 'Segna pagata',
              tone: RoundKeyTone.light,
              onPressed: () {},
            ),
            brightness: brightness,
          ),
        );
        await tester.pumpAndSettle();
        expect(face(), tokens.tile);
      }
    });

    testWidgets(
      'the amber key is as tall as it is wide: its edge is inside the '
      'circle, not a chin under it',
      (tester) async {
        final boundary = GlobalKey();
        await tester.pumpWidget(
          host(
            RepaintBoundary(
              key: boundary,
              child: ColoredBox(
                color: const Color(0xFFFFFFFF),
                child: SizedBox.square(
                  dimension: 100,
                  child: Center(
                    child: RoundKey(
                      icon: Icons.add,
                      label: 'Aggiungi',
                      tone: RoundKeyTone.amber,
                      size: 52,
                      onPressed: () {},
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        late ui.Image image;
        late ByteData bytes;
        await tester.runAsync(() async {
          image =
              await (boundary.currentContext!.findRenderObject()
                      as RenderRepaintBoundary)
                  .toImage();
          bytes = (await image.toByteData())!;
        });
        Color at(int x, int y) {
          final i = (y * image.width + x) * 4;
          return Color.fromARGB(
            bytes.getUint8(i + 3),
            bytes.getUint8(i),
            bytes.getUint8(i + 1),
            bytes.getUint8(i + 2),
          );
        }

        // What is not the white behind it: the key and whatever hangs from it.
        final scale = image.width / 100;
        var top = image.height, bottom = 0, left = image.width, right = 0;
        for (var y = 0; y < image.height; y++) {
          for (var x = 0; x < image.width; x++) {
            if (at(x, y) == const Color(0xFFFFFFFF)) continue;
            top = top < y ? top : y;
            bottom = bottom > y ? bottom : y;
            left = left < x ? left : x;
            right = right > x ? right : x;
          }
        }
        expect((bottom - top + 1) / scale, closeTo(52, 1), reason: 'height');
        expect((right - left + 1) / scale, closeTo(52, 1), reason: 'width');

        // the crescent at the foot is the edge colour, the rest the face
        final t = StrumentoTokens.light;
        final c = (50 * scale).round();
        // (the last row is the clip's own anti-aliasing, the one above is pure)
        void near(Color got, Color want) {
          for (final (g, w) in [
            (got.r, want.r),
            (got.g, want.g),
            (got.b, want.b),
          ]) {
            expect(
              (g - w).abs() * 255,
              lessThan(2),
              reason: '$got is not $want',
            );
          }
        }

        near(at(c, (50 + 24) * scale ~/ 1), t.amberEdge);
        near(at(c, (50 - 22) * scale ~/ 1), t.amber);
      },
    );

    testWidgets('says its label to a screen reader and runs its action', (
      tester,
    ) async {
      var pressed = 0;
      await tester.pumpWidget(
        host(
          RoundKey(
            icon: Icons.add,
            label: 'Aggiungi',
            onPressed: () => pressed++,
          ),
        ),
      );

      expect(find.bySemanticsLabel('Aggiungi'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Aggiungi'));
      expect(pressed, 1);
    });

    testWidgets('shows no lamp unless asked, and a lit one when asked', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          RoundKey(icon: Icons.inbox, label: 'Da rivedere', onPressed: () {}),
        ),
      );
      expect(find.byType(Lamp), findsNothing);

      await tester.pumpWidget(
        host(
          RoundKey(
            icon: Icons.inbox,
            label: 'Da rivedere',
            onPressed: () {},
            lamp: true,
          ),
        ),
      );
      expect(find.byWidgetPredicate((w) => w is Lamp && w.on), findsOneWidget);
    });

    testWidgets('without an action it is off: it does not answer a tap', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(const RoundKey(icon: Icons.add, label: 'Aggiungi')),
      );
      await tester.tap(find.bySemanticsLabel('Aggiungi'));
      expect(tester.takeException(), isNull);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Aggiungi')),
        isNot(containsSemantics(hasTapAction: true)),
      );
    });

    testWidgets('sinks while it is held and comes back when let go', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(RoundKey(icon: Icons.add, label: 'Aggiungi', onPressed: () {})),
      );
      final rest = tester.getRect(find.byKey(RoundKey.faceKey));

      final finger = await tester.startGesture(
        tester.getCenter(find.byKey(RoundKey.faceKey)),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byKey(RoundKey.faceKey)).top,
        greaterThan(rest.top),
      );

      await finger.up();
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(RoundKey.faceKey)), rest);
    });

    testWidgets(
      'the amber key is the one that adds or saves, with the ink plus',
      (tester) async {
        await tester.pumpWidget(
          host(
            RoundKey(
              icon: Icons.add,
              label: 'Aggiungi',
              tone: RoundKeyTone.amber,
              size: 48,
              onPressed: () {},
            ),
          ),
        );

        final face = tester.widget<DecoratedBox>(
          find
              .descendant(
                of: find.byKey(RoundKey.faceKey),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        expect(
          (face.decoration as BoxDecoration).color,
          StrumentoTokens.light.amber,
        );
        expect(
          tester.widget<Icon>(find.byIcon(Icons.add)).color,
          StrumentoTokens.light.onAmber,
        );
      },
    );

    testWidgets('a 36 key still has a 48 area to touch', (tester) async {
      await tester.pumpWidget(
        host(
          RoundKey(
            icon: Icons.chevron_left,
            label: 'Indietro',
            onPressed: () {},
            size: 36,
          ),
        ),
      );
      expect(tester.getSize(find.byKey(RoundKey.faceKey)), const Size(36, 36));
      expect(
        tester.getSize(find.byType(RoundKey)).shortestSide,
        greaterThanOrEqualTo(48),
      );
    });
  });
}
