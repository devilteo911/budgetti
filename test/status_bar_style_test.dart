import 'package:budgetti/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The status bar's icons follow the theme, whatever a dialog did to them: the
/// full-screen date picker left them white on the light body until the app
/// declared its own.
void main() {
  Future<SystemUiOverlayStyle> styleOf(
    WidgetTester tester,
    Brightness brightness,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.buildTheme(brightness: brightness),
        builder: AppTheme.overlayBuilder,
        home: const SizedBox(),
      ),
    );
    return tester
        .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
          find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
        )
        .value;
  }

  testWidgets('on the light theme the icons are dark', (tester) async {
    final style = await styleOf(tester, Brightness.light);
    expect(style.statusBarIconBrightness, Brightness.dark);
  });

  testWidgets('on the dark theme the icons are light', (tester) async {
    final style = await styleOf(tester, Brightness.dark);
    expect(style.statusBarIconBrightness, Brightness.light);
  });
}
