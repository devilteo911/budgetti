import 'package:budgetti/core/feel.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/core/widgets/instrument/segments.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/feel_log.dart';
import '../fixtures/load_geist.dart';

Widget host(
  Widget child, {
  double width = 330,
  Brightness brightness = Brightness.light,
}) => MaterialApp(
  theme: AppTheme.buildTheme(brightness: brightness),
  home: Scaffold(
    body: Align(
      alignment: Alignment.topCenter,
      child: SizedBox(width: width, child: child),
    ),
  ),
);

/// The slider chooses between two or three modes; the header opens a screen that
/// was opened from another one.
void main() {
  setUpAll(loadGeist);

  group('InstrumentSegments', () {
    final options = [
      (value: 'a', label: 'Sistema'),
      (value: 'b', label: 'Chiaro'),
      (value: 'c', label: 'Scuro'),
    ];

    /// The thumb's colour when it sits on [value]'s segment, else null.
    Color? faceOf(WidgetTester tester, String value) {
      final thumb = tester.getCenter(find.byKey(InstrumentSegments.thumbKey));
      final hit = tester.getRect(find.byKey(InstrumentSegments.hitKey(value)));
      if (!hit.contains(thumb)) return null;
      return (tester
                  .widget<DecoratedBox>(find.byKey(InstrumentSegments.thumbKey))
                  .decoration
              as BoxDecoration)
          .color;
    }

    testWidgets('shows every word, and the chosen one wears the inverse face', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          InstrumentSegments<String>(
            options: options,
            value: 'b',
            onChanged: (_) {},
          ),
        ),
      );

      for (final label in ['Sistema', 'Chiaro', 'Scuro']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(faceOf(tester, 'b'), StrumentoTokens.light.inverseFace);
      expect(faceOf(tester, 'a'), isNull);
      expect(
        tester.widget<Text>(find.text('Chiaro')).style?.color,
        StrumentoTokens.light.inverseText,
      );
    });

    testWidgets('dark: the chosen face is the light one', (tester) async {
      await tester.pumpWidget(
        host(
          InstrumentSegments<String>(
            options: options,
            value: 'b',
            onChanged: (_) {},
          ),
          brightness: Brightness.dark,
        ),
      );
      await tester.pumpAndSettle();

      expect(faceOf(tester, 'b'), StrumentoTokens.dark.inverseFace);
    });

    testWidgets(
      'on a sheet the groove is the sheet\'s step, so it shows in the dark too',
      (tester) async {
        for (final brightness in [Brightness.light, Brightness.dark]) {
          final t = brightness == Brightness.light
              ? StrumentoTokens.light
              : StrumentoTokens.dark;
          for (final onSheet in [false, true]) {
            await tester.pumpWidget(
              host(
                InstrumentSegments<String>(
                  options: options,
                  value: 'a',
                  onChanged: (_) {},
                  onSheet: onSheet,
                ),
                brightness: brightness,
              ),
            );
            await tester.pumpAndSettle();
            final box = tester
                .widgetList<DecoratedBox>(
                  find.descendant(
                    of: find.byType(InstrumentSegments<String>),
                    matching: find.byType(DecoratedBox),
                  ),
                )
                .first;
            expect(
              (box.decoration as BoxDecoration).color,
              onSheet ? t.sheetTile : t.tile,
              reason: '$brightness onSheet=$onSheet',
            );
          }
        }
      },
    );

    testWidgets('touching another word reports it', (tester) async {
      String? picked;
      await tester.pumpWidget(
        host(
          InstrumentSegments<String>(
            options: options,
            value: 'a',
            onChanged: (v) => picked = v,
          ),
        ),
      );

      await tester.tap(find.text('Scuro'));
      expect(picked, 'c');
    });

    testWidgets(
      'a word is never broken, at the narrowest phone, in either language',
      (tester) async {
        for (final words in [
          ['Sistema', 'Chiaro', 'Scuro'],
          ['System', 'Light', 'Dark'],
          ['Sistema', 'Italiano', 'English'],
        ]) {
          await tester.pumpWidget(
            host(
              InstrumentSegments<int>(
                options: [
                  for (var i = 0; i < 3; i++) (value: i, label: words[i]),
                ],
                value: 0,
                onChanged: (_) {},
              ),
              width:
                  256, // a 320 dp phone: margins and the card's padding taken off
            ),
          );
          for (final word in words) {
            // The word fits when the room it got is its natural width: an ellipsis or a
            // break would leave it narrower than that.
            final box = tester.renderObject<RenderBox>(find.text(word));
            expect(
              box.size.width,
              greaterThanOrEqualTo(box.getMaxIntrinsicWidth(double.infinity)),
              reason: '"$word" is cut',
            );
          }
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      'each segment is a button of at least 48, and says which one is on',
      (tester) async {
        await tester.pumpWidget(
          host(
            InstrumentSegments<String>(
              options: options,
              value: 'b',
              onChanged: (_) {},
            ),
          ),
        );

        expect(
          tester.getSize(find.byKey(InstrumentSegments.hitKey('a'))).height,
          greaterThanOrEqualTo(48),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel('Chiaro')),
          containsSemantics(
            isButton: true,
            isSelected: true,
            hasTapAction: true,
          ),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel('Scuro')),
          isNot(containsSemantics(isSelected: true)),
        );
      },
    );
  });

  group('InstrumentSegments, held and carried', () {
    final options = [
      (value: 'a', label: 'Sistema'),
      (value: 'b', label: 'Chiaro'),
      (value: 'c', label: 'Scuro'),
    ];

    late String value;
    final reported = <String>[];

    Future<void> pump(WidgetTester tester, {String start = 'a'}) async {
      value = start;
      reported.clear();
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => InstrumentSegments<String>(
              options: options,
              value: value,
              onChanged: (v) => set(() {
                reported.add(v);
                value = v;
              }),
            ),
          ),
        ),
      );
    }

    Offset thumb(WidgetTester tester) =>
        tester.getCenter(find.byKey(InstrumentSegments.thumbKey));

    Offset centreOf(WidgetTester tester, String v) =>
        tester.getCenter(find.byKey(InstrumentSegments.hitKey(v)));

    testWidgets('a finger carries the thumb, and each edge it crosses chooses '
        'and clicks', (tester) async {
      final log = FeelLog.start();
      await pump(tester);
      final from = centreOf(tester, 'a');

      final g = await tester.startGesture(from);
      await g.moveTo(from + const Offset(40, 0)); // past the touch slop
      await g.moveTo(centreOf(tester, 'b'));
      await tester.pump();
      // under the finger, not on a word yet nor animating there
      expect(thumb(tester).dx, closeTo(centreOf(tester, 'b').dx, 1));
      await g.moveTo(centreOf(tester, 'c'));
      await tester.pump();

      expect(reported, ['b', 'c']);
      expect(log.count(Feel.detent), 2);
      expect(thumb(tester).dx, closeTo(centreOf(tester, 'c').dx, 1));
      await g.up();
      await tester.pumpAndSettle();
    });

    testWidgets('between two words each takes the thumb\'s colour only where '
        'the thumb is under it', (tester) async {
      await pump(tester);
      final a = centreOf(tester, 'a');
      final between = Offset((a.dx + centreOf(tester, 'b').dx) / 2, a.dy);
      Color? colour(String label) =>
          tester.widget<Text>(find.text(label)).style?.color;

      expect(find.byType(ShaderMask), findsNothing, reason: 'at rest: plain');
      final g = await tester.startGesture(a);
      await g.moveTo(a + const Offset(30, 0));
      await g.moveTo(between);
      await tester.pump();

      // halfway: the two words under the thumb are cut by its edges
      expect(
        find.descendant(
          of: find.byKey(InstrumentSegments.hitKey('a')),
          matching: find.byType(ShaderMask),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(InstrumentSegments.hitKey('b')),
          matching: find.byType(ShaderMask),
        ),
        findsOneWidget,
      );
      await g.up();
      await tester.pumpAndSettle();
      expect(find.byType(ShaderMask), findsNothing);
      expect(colour('Chiaro'), StrumentoTokens.light.inverseText);
      expect(colour('Sistema'), StrumentoTokens.light.soft);
    });

    testWidgets('let go, the thumb settles on the word it chose, with a '
        'landing', (tester) async {
      final log = FeelLog.start();
      await pump(tester);
      final a = centreOf(tester, 'a');

      final g = await tester.startGesture(a);
      await g.moveTo(a + const Offset(30, 0));
      await g.moveTo(centreOf(tester, 'b') + const Offset(14, 0));
      await g.up();
      await tester.pumpAndSettle();

      expect(thumb(tester).dx, closeTo(centreOf(tester, 'b').dx, 0.5));
      expect(log.count(Feel.land), 1);
    });

    testWidgets('a tap sends the thumb across with one click', (tester) async {
      final log = FeelLog.start();
      await pump(tester);

      await tester.tap(find.text('Scuro'));
      await tester.pump(); // the animation starts on this frame
      await tester.pump(const Duration(milliseconds: 60));
      // on its way: neither where it was nor there yet
      expect(thumb(tester).dx, greaterThan(centreOf(tester, 'a').dx));
      expect(thumb(tester).dx, lessThan(centreOf(tester, 'c').dx));
      await tester.pumpAndSettle();

      expect(thumb(tester).dx, closeTo(centreOf(tester, 'c').dx, 0.5));
      expect(reported, ['c']);
      expect(log.played, [Feel.detent]);
    });

    testWidgets('touching the word already chosen clicks nothing', (
      tester,
    ) async {
      final log = FeelLog.start();
      await pump(tester, start: 'b');

      await tester.tap(find.text('Chiaro'));
      await tester.pumpAndSettle();

      expect(log.calls, isEmpty);
    });

    testWidgets('pushed past the end of the groove it knocks, once', (
      tester,
    ) async {
      final log = FeelLog.start();
      await pump(tester, start: 'c');
      final c = centreOf(tester, 'c');
      final edge = tester.getRect(find.byType(InstrumentSegments<String>));

      final g = await tester.startGesture(c);
      await g.moveTo(c + const Offset(-30, 0));
      await g.moveTo(c);
      for (var i = 1; i <= 4; i++) {
        await g.moveTo(Offset(edge.right + 10.0 * i, c.dy));
        await tester.pump();
      }

      expect(log.count(Feel.stop), 1, reason: 'one push, one knock');
      expect(reported, isEmpty);
      await g.up();
      await tester.pumpAndSettle();
      expect(value, 'c');
    });

    testWidgets('a parent that refuses the change gets the thumb back', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          InstrumentSegments<String>(
            options: options,
            value: 'a',
            onChanged: (_) {}, // never accepts
          ),
        ),
      );
      final a = centreOf(tester, 'a');

      final g = await tester.startGesture(a);
      await g.moveTo(a + const Offset(30, 0));
      await g.moveTo(centreOf(tester, 'c'));
      await g.up();
      await tester.pumpAndSettle();

      expect(thumb(tester).dx, closeTo(a.dx, 0.5));
    });
  });

  group('InstrumentHeader', () {
    testWidgets('a title, and a back key that closes the screen', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.buildTheme(brightness: Brightness.light),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const Scaffold(
                        body: SafeArea(
                          child: InstrumentHeader(title: 'Aspetto'),
                        ),
                      ),
                    ),
                  ),
                  child: const Text('apri'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('apri'));
      await tester.pumpAndSettle();

      expect(find.text('Aspetto'), findsOneWidget);
      await tester.tap(
        find.bySemanticsLabel(
          MaterialLocalizations.of(
            tester.element(find.text('Aspetto')),
          ).backButtonTooltip,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Aspetto'), findsNothing);
      expect(find.text('apri'), findsOneWidget);
    });

    testWidgets('a root screen has no back key, and its title stays put', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(const InstrumentHeader(title: 'Impostazioni', back: false)),
      );
      final withKey = tester.getCenter(find.text('Impostazioni'));

      expect(find.byType(RoundKey), findsNothing);
      expect(find.text('Impostazioni'), findsOneWidget);

      await tester.pumpWidget(
        host(const InstrumentHeader(title: 'Impostazioni')),
      );
      expect(
        tester.getCenter(find.text('Impostazioni')),
        withKey,
        reason: 'the title does not jump between a root and its subpages',
      );
    });

    testWidgets('a trailing key sits at the other end', (tester) async {
      await tester.pumpWidget(
        host(
          InstrumentHeader(
            title: 'Conti',
            onBack: () {},
            trailing: const SizedBox(key: Key('end'), width: 48, height: 48),
          ),
        ),
      );

      expect(find.byKey(const Key('end')), findsOneWidget);
      expect(find.text('Conti'), findsOneWidget);
    });
  });
}
