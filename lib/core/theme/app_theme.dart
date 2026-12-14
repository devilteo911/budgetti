import 'package:budgetti/core/theme/strumento.dart';
import 'package:flutter/material.dart';

/// Palette choices inspired by OpenHub-Store/Github-Store.
enum AppPalette {
  ocean,
  mint,
  purple,
  slate,
  amber,
  dynamic;

  String get label => switch (this) {
        AppPalette.ocean => 'Ocean',
        AppPalette.mint => 'Mint',
        AppPalette.purple => 'Purple',
        AppPalette.slate => 'Slate',
        AppPalette.amber => 'Amber',
        AppPalette.dynamic => 'Monet',
      };

  Color get seed => switch (this) {
        AppPalette.ocean => const Color(0xFF2A638A),
        AppPalette.mint => const Color(0xFF356859),
        AppPalette.purple => const Color(0xFF6750A4),
        AppPalette.slate => const Color(0xFF535E6C),
        AppPalette.amber => const Color(0xFF8B5000),
        // Unused: dynamic schemes come from the wallpaper, not a seed.
        AppPalette.dynamic => const Color(0xFF356859),
      };

  /// Swatch shown in palette picker (uses dark-mode primary for contrast).
  /// Placeholder for `dynamic` — the picker paints the live wallpaper color.
  Color get swatch => switch (this) {
        AppPalette.ocean => const Color(0xFF98CCF9),
        AppPalette.mint => const Color(0xFF9CD1BD),
        AppPalette.purple => const Color(0xFFCFBCFF),
        AppPalette.slate => const Color(0xFFB4C7D9),
        AppPalette.amber => const Color(0xFFFFB870),
        AppPalette.dynamic => const Color(0xFF9CD1BD),
      };
}

class AppTheme {
  AppTheme._();

  /// The Strumento theme, light or dark: the boards' tokens and Geist.
  /// [amoled] only turns the dark body pure black.
  static ThemeData buildTheme({required Brightness brightness, bool amoled = false}) {
    final dark = brightness == Brightness.dark;
    var t = dark ? StrumentoTokens.dark : StrumentoTokens.light;
    if (dark && amoled) t = t.copyWith(body: const Color(0xFF000000));

    // Colour is reserved (the lamp, the amber key): the accent of a plain
    // control is the ink, so a selected chip or a button reads as a dark key.
    final scheme = ColorScheme(
      brightness: brightness,
      primary: t.inverseFace,
      onPrimary: t.inverseText,
      secondary: t.soft,
      onSecondary: t.inverseText,
      // A selected chip or segment is the dark key (Material paints it with
      // secondaryContainer), not the grey of `secondary`.
      secondaryContainer: t.inverseFace,
      onSecondaryContainer: t.inverseText,
      // Amber is the one key that adds or saves: it is read from the tokens by
      // that key alone, so no plain widget borrows it through the scheme.
      tertiary: t.soft,
      onTertiary: t.inverseText,
      error: t.lampText,
      onError: dark ? t.body : t.sheet,
      surface: t.body,
      onSurface: t.ink,
      onSurfaceVariant: t.soft,
      surfaceContainerLowest: t.screen,
      surfaceContainerLow: t.body,
      surfaceContainer: t.sheet,
      surfaceContainerHigh: t.tile,
      surfaceContainerHighest: t.tile,
      outline: t.soft,
      outlineVariant: t.soft.withValues(alpha: 0.3),
      inverseSurface: t.ink,
      onInverseSurface: t.body,
    );

    final textTheme = TextTheme(
      displayLarge: StrumentoText.figure,
      displayMedium: StrumentoText.figureSheet,
      displaySmall: StrumentoText.title,
      headlineLarge: StrumentoText.title,
      headlineMedium: StrumentoText.name,
      headlineSmall: StrumentoText.section,
      titleLarge: StrumentoText.name,
      titleMedium: StrumentoText.value,
      titleSmall: StrumentoText.control,
      bodyLarge: StrumentoText.text,
      bodyMedium: StrumentoText.detail,
      bodySmall: StrumentoText.label,
      labelLarge: StrumentoText.control,
      labelMedium: StrumentoText.label,
      labelSmall: StrumentoText.label,
    ).apply(bodyColor: t.ink, displayColor: t.ink);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: StrumentoText.family,
      extensions: [t],
      scaffoldBackgroundColor: t.body,
      canvasColor: t.body,
      appBarTheme: AppBarTheme(
        backgroundColor: t.body,
        foregroundColor: t.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 80,
        titleSpacing: 16,
        centerTitle: false,
        actionsPadding: const EdgeInsets.only(right: 8),
      ),
      cardTheme: CardThemeData(
        color: t.tile,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      textTheme: textTheme,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.tile,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        hintStyle: TextStyle(color: t.soft),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          foregroundColor: scheme.onPrimary,
          backgroundColor: scheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: t.sheet,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
    );
  }
}
