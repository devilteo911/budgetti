import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/features/stats/widgets/stats_charts.dart';
import 'package:budgetti/features/stats/widgets/stats_parts.dart';
import 'package:budgetti/features/transactions/widgets/month_ruler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'fixtures/load_geist.dart';

Widget host(Widget child) => MaterialApp(
  theme: AppTheme.buildTheme(brightness: Brightness.light),
  home: Scaffold(
    body: Padding(padding: const EdgeInsets.all(26), child: child),
  ),
);

/// What Partita IVA asked of the shared Statistiche parts: the bars in pairs, a
/// figure with its cents, a ruler of fewer than five names. (The month rulers and
/// the single-series bars keep the cases of stats_screen_test.dart and
/// movimenti_screen_test.dart.)
void main() {
  setUpAll(loadGeist);

  final t = StrumentoTokens.light;
  final grey = t.soft.withValues(alpha: 0.72);
  RenderObject paint(WidgetTester tester) => tester.renderObject(
    find
        .descendant(
          of: find.byType(BarsChart),
          matching: find.byType(CustomPaint),
        )
        .first,
  );

  group('BarsChart', () {
    final cur = [for (var i = 0; i < 12; i++) 100.0 + i];
    final prev = [for (var i = 0; i < 12; i++) 50.0 + i];

    testWidgets(
      'with a second series: a grey bar and an ink bar a month, the grey to the left',
      (tester) async {
        await tester.pumpWidget(
          host(BarsChart(values: cur, previous: prev, height: 172)),
        );

        expect(paint(tester), paintsExactlyCountTimes(#drawRRect, 24));
        final bars = tester.renderObject<RenderBox>(find.byType(BarsChart));
        final slot = bars.size.width / 12;
        // the first month: grey from the left edge of the pair, ink right after it
        final barW = ((slot * 0.7 - 2) / 2).clamp(0.0, 10.0);
        final left = (slot - 2 * barW - 2) / 2;
        expect(
          paint(tester),
          paints
            ..rrect(
              rrect: RRect.fromRectAndCorners(
                // no letters under it: the axis is the foot of the box; 26 dp of head room
                Rect.fromLTRB(
                  left,
                  172 - 50 / 111 * (172 - 26),
                  left + barW,
                  172,
                ),
                topLeft: const Radius.circular(2),
                topRight: const Radius.circular(2),
              ),
              color: grey,
            )
            ..rrect(color: t.ink),
        );
      },
    );

    testWidgets('with an empty second series: ink bars alone', (tester) async {
      await tester.pumpWidget(
        host(BarsChart(values: cur, previous: const [], height: 172)),
      );

      expect(paint(tester), paintsExactlyCountTimes(#drawRRect, 12));
      expect(paint(tester), paints..rrect(color: t.ink));
    });

    testWidgets(
      'without one: Statistiche\'s bars, grey, the highlighted one ink',
      (tester) async {
        await tester.pumpWidget(
          host(BarsChart(values: cur, highlight: 3, height: 172)),
        );

        expect(paint(tester), paintsExactlyCountTimes(#drawRRect, 12));
        expect(paint(tester), paints..rrect(color: grey));
      },
    );

    testWidgets('a month with nothing has no bar, in either series', (
      tester,
    ) async {
      final zeros = List.filled(12, 0.0);
      await tester.pumpWidget(
        host(
          BarsChart(values: [0, ...cur.skip(1)], previous: zeros, height: 172),
        ),
      );

      expect(paint(tester), paintsExactlyCountTimes(#drawRRect, 11));
    });
  });

  group('StatsReading, the cents and the provisional figure', () {
    final it = NumberFormat.simpleCurrency(name: 'EUR', locale: 'it_IT');
    String text(WidgetTester tester) => tester
        .widget<Text>(find.byKey(StatsReading.figureKey))
        .textSpan!
        .toPlainText();

    testWidgets(
      'the cents small after the whole part, the currency after them',
      (tester) async {
        await tester.pumpWidget(
          host(
            StatsReading(
              label: 'Netto',
              figure: '40.377',
              fraction: ',26',
              currency: it,
            ),
          ),
        );

        expect(text(tester), '40.377,26 €');
        final spans =
            (tester.widget<Text>(find.byKey(StatsReading.figureKey)).textSpan!
                    as TextSpan)
                .children!
                .cast<TextSpan>();
        final cents = spans.firstWhere((s) => s.text == ',26');
        expect(
          cents.style!.fontSize,
          lessThan(
            spans.firstWhere((s) => s.text == '40.377').style?.fontSize ?? 46,
          ),
        );
      },
    );

    testWidgets('no figure is dashes and never cents', (tester) async {
      await tester.pumpWidget(
        host(
          StatsReading(
            label: 'Netto',
            figure: null,
            fraction: ',26',
            currency: it,
          ),
        ),
      );

      expect(text(tester), '––,–– €');
    });

    testWidgets('muted: the soft grey instead of the ink', (tester) async {
      Color colour() => tester
          .widget<Text>(find.byKey(StatsReading.figureKey))
          .textSpan!
          .style!
          .color!;
      await tester.pumpWidget(
        host(StatsReading(label: 'x', figure: '1', currency: it)),
      );
      expect(colour(), t.ink);

      await tester.pumpWidget(
        host(StatsReading(label: 'x', figure: '1', currency: it, muted: true)),
      );
      expect(colour(), t.soft);
    });
  });

  group('MonthRuler with fewer than five names', () {
    // 338 dp wide: the board's 390 less its 26 dp margins. The names of the board's
    // years (2023 ... 2026) stand at 54, 148, 242 and 336 of the 390, that is 28.6,
    // 122.2, 215.8 and 309.4 from the ruler's left edge.
    Future<List<double>> pump(
      WidgetTester tester,
      List<int> years, {
      int? selected,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.buildTheme(brightness: Brightness.light),
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 338,
                child: MonthRuler(
                  months: [for (final y in years) DateTime(y)],
                  selected: DateTime(selected ?? years.last),
                  nameOf: (m, _) => '${m.year}',
                  fullOf: (m, _) => '${m.year}',
                  onSelect: (_) {},
                  onStep: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      // the names glide to a new layout; read it where they have settled
      await tester.pumpAndSettle();
      return [for (final y in years) tester.getCenter(find.text('$y')).dx];
    }

    testWidgets(
      'four years: a group of five ticks under each, the groups spread edge to edge',
      (tester) async {
        final at = await pump(tester, [2023, 2024, 2025, 2026]);

        for (final (i, x) in [28.6, 122.2, 215.8, 309.4].indexed) {
          expect(at[i], closeTo(x, 1), reason: 'name $i');
        }
        // the chosen tick is the middle one of the last group
        final tick = tester.getCenter(
          find.byKey(MonthRuler.tickKey(DateTime(2026))),
        );
        expect(tick.dx, closeTo(at[3], 1.2));
      },
    );

    testWidgets('one year stands in the middle, two at the two ends', (
      tester,
    ) async {
      expect((await pump(tester, [2026])).single, closeTo(169, 1));
      final two = await pump(tester, [2025, 2026]);
      expect(two[0], closeTo(28.6, 1));
      expect(two[1], closeTo(309.4, 1));
    });

    testWidgets('five names keep the scale of Movimenti', (tester) async {
      final at = await pump(tester, [2022, 2023, 2024, 2025, 2026]);

      // names on the 3rd tick of five groups of 25 ticks: 0.5 + (2 + 5k) * 337 / 24
      for (var k = 0; k < 5; k++) {
        expect(
          at[k],
          closeTo(0.5 + (2 + 5 * k) * 337 / 24, 1),
          reason: 'name $k',
        );
      }
    });
  });
}
