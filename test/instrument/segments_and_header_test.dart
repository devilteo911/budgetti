import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/core/widgets/instrument/segments.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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

    Color? faceOf(WidgetTester tester, String value) =>
        (tester
                    .widget<AnimatedContainer>(
                      find.byKey(InstrumentSegments.faceKey(value)),
                    )
                    .decoration
                as BoxDecoration?)
            ?.color;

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
            final box = tester.widgetList<DecoratedBox>(
              find.descendant(
                of: find.byType(InstrumentSegments<String>),
                matching: find.byType(DecoratedBox),
              ),
            ).first;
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
