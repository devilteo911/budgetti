import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/tick_ruler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Widget child) => MaterialApp(
  theme: AppTheme.buildTheme(brightness: Brightness.light),
  home: Scaffold(
    body: Center(child: SizedBox(width: 330, child: child)),
  ),
);

/// A month, or a plan, as a row of ticks: what is behind us dark, what is over
/// the limit orange, what is left pale, and one taller tick for "today".
void main() {
  Color colour(WidgetTester tester, int i) =>
      tester.widget<ColoredBox>(find.byKey(TickRuler.tickKey(i))).color;
  double height(WidgetTester tester, int i) =>
      tester.getSize(find.byKey(TickRuler.tickKey(i))).height;

  final t = StrumentoTokens.light;
  final pale = t.soft.withValues(alpha: 0.3);

  testWidgets(
    'draws one tick per step: spent dark, over the limit orange, left pale',
    (tester) async {
      await tester.pumpWidget(
        host(const TickRuler(count: 31, filled: 14, over: 3)),
      );

      expect(
        find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey &&
              '${(w.key as ValueKey).value}'.startsWith('tick-'),
        ),
        findsNWidgets(31),
      );
      expect(colour(tester, 0), t.ink);
      expect(colour(tester, 13), t.ink);
      expect(colour(tester, 14), t.lamp);
      expect(colour(tester, 16), t.lamp);
      expect(colour(tester, 17), pale);
      expect(colour(tester, 30), pale);
    },
  );

  testWidgets('"today" is one taller tick', (tester) async {
    await tester.pumpWidget(
      host(const TickRuler(count: 31, filled: 14, marker: 13)),
    );

    expect(height(tester, 13), greaterThan(height(tester, 12)));
    expect(height(tester, 13), greaterThan(height(tester, 14)));
  });

  testWidgets(
    'a limit that is not reached stays all pale beyond the filled ones',
    (tester) async {
      await tester.pumpWidget(host(const TickRuler(count: 12, filled: 0)));

      for (var i = 0; i < 12; i++) {
        expect(colour(tester, i), pale, reason: 'tick $i');
      }
    },
  );

  testWidgets('it is a picture: a screen reader reads the text beside it', (
    tester,
  ) async {
    await tester.pumpWidget(host(const TickRuler(count: 31, filled: 14)));

    expect(find.bySemanticsLabel(RegExp('.')), findsNothing);
  });
}
