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
      ('text', StrumentoText.body, 15, FontWeight.w400),
      ('detail', StrumentoText.detail, 14, FontWeight.w400),
      ('label', StrumentoText.label, 13, FontWeight.w400),
    ];

    for (final (name, style, size, weight) in sizes) {
      test('$name is Geist $size, $weight, with tabular figures', () {
        expect(style.fontFamily, 'Geist');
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
      expect(theme.textTheme.bodyMedium?.fontFamily, 'Geist');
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

    test('the amber key and the lamp are not the theme accent', () {
      // Colour is reserved: a button that is not the amber key is not amber.
      final scheme = AppTheme.buildTheme(brightness: Brightness.light).colorScheme;
      expect(scheme.primary, isNot(StrumentoTokens.light.amber));
      expect(scheme.primary, isNot(StrumentoTokens.light.lamp));
    });
  });
}
