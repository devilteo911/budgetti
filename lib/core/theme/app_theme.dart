import 'package:budgetti/core/theme/strumento.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

class AppTheme {
  AppTheme._();

  /// `MaterialApp.builder`: the status bar's icons follow the theme. Left
  /// alone they keep whatever the last route that set them chose, and the
  /// full-screen date picker left them white on the light body.
  static Widget overlayBuilder(BuildContext context, Widget? child) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: dark ? Brightness.dark : Brightness.light,
      ),
      child: child ?? const SizedBox.shrink(),
    );
  }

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
      // The switch is the board's: amber groove when on, a grey one when off, a dark
      // knob. In dark the off groove is as dark as the knob (the board's own knob is
      // 1.1:1 there), so the off knob turns soft grey: 3:1, where it can be seen.
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return t.soft.withValues(alpha: 0.5);
          return dark && !states.contains(WidgetState.selected) ? t.soft : t.keyFace;
        }),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? t.amber : t.track,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        // M3 draws an off knob at 16 dp unless it carries an icon; the boards have
        // 24 on and off, and an Icon(null) paints nothing.
        thumbIcon: const WidgetStatePropertyAll(Icon(null)),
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
