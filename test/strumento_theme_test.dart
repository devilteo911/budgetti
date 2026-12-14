import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The theme is the Strumento one: the boards' colours in light and dark (and
/// pure black for the AMOLED switch), Geist at the boards' sizes.
void main() {
  group('text styles, as the boards size them', () {
    // name, style, size, weight — Componenti and Regole, "Testo" / "Una sola famiglia".
    final sizes = <(String, TextStyle, double, FontWeight)>[
      ('figure (display)', StrumentoText.figure, 62, FontWeight.w300),
      ('figure (sheet)', StrumentoText.figureSheet, 46, FontWeight.w300),
      ('title', StrumentoText.title, 34, FontWeight.w600),
      ('name', StrumentoText.name, 21, FontWeight.w600),
      ('section', StrumentoText.section, 19, FontWeight.w600),
      ('value', StrumentoText.value, 16, FontWeight.w500),
      ('text', StrumentoText.text, 15, FontWeight.w400),
      ('detail', StrumentoText.detail, 14, FontWeight.w400),
      ('label', StrumentoText.label, 13, FontWeight.w400),
      ('control', StrumentoText.control, 14, FontWeight.w500),
    ];

    for (final (name, style, size, weight) in sizes) {
      test('$name is Geist $size, $weight, with tabular figures', () {
        expect(style.fontFamily, StrumentoText.family);
        expect(style.fontSize, size);
        expect(style.fontWeight, weight);
        expect(style.fontFeatures, contains(const FontFeature.tabularFigures()));
      });
    }

    test('nothing is set smaller than 12', () {
      for (final (_, style, _, _) in sizes) {
        expect(style.fontSize, greaterThanOrEqualTo(12));
      }
    });
  });

  group('StrumentoTokens.of', () {
    testWidgets('a bare ThemeData reads as the plain light or dark set', (tester) async {
      late StrumentoTokens seen;
      Widget probe(Brightness b) => MaterialApp(
            theme: ThemeData(brightness: b),
            home: Builder(builder: (context) {
              seen = StrumentoTokens.of(context);
              return const SizedBox();
            }),
          );

      await tester.pumpWidget(probe(Brightness.light));
      expect(seen, StrumentoTokens.light);
      await tester.pumpWidget(probe(Brightness.dark));
      await tester.pumpAndSettle();
      expect(seen, StrumentoTokens.dark);
    });
  });

  group('ThemeData', () {
    test('light: the grey body, ink text, Geist', () {
      final theme = AppTheme.buildTheme(brightness: Brightness.light);
      const t = StrumentoTokens.light;

      expect(theme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor, t.body);
      expect(theme.colorScheme.surface, t.body);
      expect(theme.colorScheme.onSurface, t.ink);
      expect(theme.colorScheme.onSurfaceVariant, t.soft);
      expect(theme.extension<StrumentoTokens>(), t);
      expect(theme.textTheme.bodyMedium?.fontFamily, StrumentoText.family);
      expect(theme.textTheme.bodyMedium?.color, t.ink);
    });

    test('dark: the dark body and its light ink', () {
      final theme = AppTheme.buildTheme(brightness: Brightness.dark);
      const t = StrumentoTokens.dark;

      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, t.body);
      expect(theme.colorScheme.onSurface, t.ink);
      expect(theme.extension<StrumentoTokens>(), t);
    });

    test('AMOLED turns the dark body pure black and nothing else', () {
      final theme = AppTheme.buildTheme(brightness: Brightness.dark, amoled: true);

      expect(theme.scaffoldBackgroundColor, const Color(0xFF000000));
      expect(theme.colorScheme.surface, const Color(0xFF000000));
      expect(theme.extension<StrumentoTokens>()!.tile, StrumentoTokens.dark.tile);
    });

    // Every label the theme puts on a coloured face reads at AA (4.5:1), in both
    // themes and AMOLED: the pairs the Material widgets take from the scheme.
    for (final (name, brightness, amoled) in [
      ('light', Brightness.light, false),
      ('dark', Brightness.dark, false),
      ('AMOLED', Brightness.dark, true),
    ]) {
      test('[$name] each label on its face reads at AA', () {
        final c = AppTheme.buildTheme(brightness: brightness, amoled: amoled).colorScheme;
        final pairs = {
          'onPrimary/primary': (c.onPrimary, c.primary),
          'onSecondary/secondary': (c.onSecondary, c.secondary),
          'onTertiary/tertiary': (c.onTertiary, c.tertiary),
          'onError/error': (c.onError, c.error),
          'onSurface/surface': (c.onSurface, c.surface),
          'onSurfaceVariant/surface': (c.onSurfaceVariant, c.surface),
          'onSurface/tile': (c.onSurface, c.surfaceContainerHigh),
          'onSurfaceVariant/tile': (c.onSurfaceVariant, c.surfaceContainerHigh),
          'onInverseSurface/inverseSurface': (c.onInverseSurface, c.inverseSurface),
        };
        pairs.forEach((pair, colours) {
          expect(_contrast(colours.$1, colours.$2), greaterThanOrEqualTo(4.5), reason: pair);
        });
      });
    }

    test('an off switch shows where its knob is: 3:1 against the groove, in both themes', () {
      for (final b in Brightness.values) {
        final sw = AppTheme.buildTheme(brightness: b).switchTheme;
        expect(
          _contrast(sw.thumbColor!.resolve({})!, sw.trackColor!.resolve({})!),
          greaterThanOrEqualTo(3),
          reason: '$b',
        );
      }
    });

    test('a switch is an amber groove with a dark knob when on, the grey groove when off', () {
      for (final b in Brightness.values) {
        final t = b == Brightness.dark ? StrumentoTokens.dark : StrumentoTokens.light;
        final sw = AppTheme.buildTheme(brightness: b).switchTheme;
        expect(sw.trackColor!.resolve({WidgetState.selected}), t.amber, reason: '$b on');
        expect(sw.trackColor!.resolve({}), t.track, reason: '$b off');
        expect(sw.thumbColor!.resolve({WidgetState.selected}), t.keyFace, reason: '$b knob on');
        // Light: the same dark knob. Dark: the groove is as dark as the knob, so the
        // knob turns soft grey (see the test above).
        expect(sw.thumbColor!.resolve({}), b == Brightness.dark ? t.soft : t.keyFace, reason: '$b knob off');
      }
    });

    test('a selected chip or segment wears the inverse pair: the ink key, not grey', () {
      // Material paints a selected SegmentedButton / ChoiceChip / FilterChip with
      // secondaryContainer; the boards draw it as the dark key with light text.
      for (final b in Brightness.values) {
        final c = AppTheme.buildTheme(brightness: b).colorScheme;
        final t = b == Brightness.dark ? StrumentoTokens.dark : StrumentoTokens.light;
        expect(c.secondaryContainer, t.inverseFace, reason: '$b face');
        expect(c.onSecondaryContainer, t.inverseText, reason: '$b text');
      }
    });

    test('amber is the one key, never a theme colour a plain widget borrows', () {
      // scheme.tertiary paints transfers, a prediction, an icon: amber on the
      // light body reads at 1.5:1. The key takes StrumentoTokens.amber directly.
      for (final b in Brightness.values) {
        expect(AppTheme.buildTheme(brightness: b).colorScheme.tertiary,
            isNot(StrumentoTokens.light.amber),
            reason: '$b');
      }
    });

    test('the amber key and the lamp are not the theme accent', () {
      // Colour is reserved: a button that is not the amber key is not amber.
      final scheme = AppTheme.buildTheme(brightness: Brightness.light).colorScheme;
      expect(scheme.primary, isNot(StrumentoTokens.light.amber));
      expect(scheme.primary, isNot(StrumentoTokens.light.lamp));
    });
  });
}

/// WCAG contrast ratio of two opaque colours.
double _contrast(Color a, Color b) {
  final hi = a.computeLuminance() > b.computeLuminance() ? a : b;
  final lo = identical(hi, a) ? b : a;
  return (hi.computeLuminance() + 0.05) / (lo.computeLuminance() + 0.05);
}
