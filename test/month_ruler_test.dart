import 'package:budgetti/core/feel.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/features/transactions/widgets/month_ruler.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/models/period.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'fixtures/feel_log.dart';
import 'fixtures/load_geist.dart';

/// The month ruler as a tape: pulled by a finger it runs, each tick a tick, each
/// month a click, and at the present it knocks.
void main() {
  final now = DateTime(2026, 12, 14);

  setUpAll(() async {
    await loadGeist();
    await initializeDateFormatting('it');
  });

  late DateTime month;
  final steps = <int>[];

  Future<void> pump(WidgetTester tester, {DateTime? start}) async {
    month = start ?? DateTime(2026, 12);
    steps.clear();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.buildTheme(brightness: Brightness.light),
        home: Scaffold(
          body: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 362,
              child: StatefulBuilder(
                builder: (context, set) => MonthRuler(
                  months: rulerMonths(month, now),
                  selected: month,
                  onSelect: (m) => set(() => month = m),
                  onStep: (d) => set(() {
                    steps.add(d);
                    month = stepMonth(month, d, now);
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Where the pale ticks stand: the 1 × 8 boxes of the scale (the same const
  /// widget many times over, so by element, not by widget).
  List<double> scale(WidgetTester tester) => [
    for (final e
        in find
            .byWidgetPredicate(
              (w) => w is SizedBox && w.width == 1 && w.height == 8,
            )
            .evaluate())
      (e.renderObject! as RenderBox).localToGlobal(Offset.zero).dx,
  ]..sort();

  Future<TestGesture> pull(
    WidgetTester tester,
    double total, {
    double each = 6,
  }) async {
    final g = await tester.startGesture(
      tester.getCenter(find.byType(MonthRuler)),
    );
    final dir = total.sign;
    await g.moveBy(Offset(dir * 20, 0)); // past the touch slop
    for (var done = 0.0; done < total.abs(); done += each) {
      await g.moveBy(Offset(dir * each, 0));
      await tester.pump(const Duration(milliseconds: 8));
    }
    return g;
  }

  testWidgets('the scale runs under the finger and settles on its marks', (
    tester,
  ) async {
    FeelLog.start();
    await pump(tester);
    final rest = scale(tester);

    final g = await pull(tester, 30, each: 3);
    final moving = scale(tester);
    expect(moving, isNot(rest));
    expect(moving.length, rest.length, reason: 'no tick is lost on the way');

    await g.up();
    await tester.pumpAndSettle();
    final settled = scale(tester);
    expect(settled.length, rest.length);
    for (var i = 0; i < rest.length; i++) {
      expect(settled[i], closeTo(rest[i], 0.01), reason: 'tick $i');
    }
  });

  testWidgets('every tick that passes is a tick, every month a click', (
    tester,
  ) async {
    final log = FeelLog.start();
    await pump(tester);

    final g = await pull(tester, 160);
    await g.up();
    await tester.pumpAndSettle();

    expect(steps, everyElement(-1), reason: 'to the right is back in time');
    expect(steps.length, greaterThanOrEqualTo(2));
    expect(log.count(Feel.detent), steps.length);
    // five ticks to a month, so far more ticks than months
    expect(log.count(Feel.scrub), greaterThan(steps.length));
    expect(log.count(Feel.land), 1, reason: 'a landing, when it lets go');
  });

  testWidgets('a month changes past the middle of its span, not at its start', (
    tester,
  ) async {
    FeelLog.start();
    await pump(tester);

    // one month of the scale is 5 × (361 / 24) ≈ 75 dp
    var g = await pull(tester, 30);
    expect(steps, isEmpty, reason: 'two fifths of a month');
    await g.up();
    await tester.pumpAndSettle();

    g = await pull(tester, 60);
    await g.up();
    await tester.pumpAndSettle();
    expect(steps, [-1]);
  });

  testWidgets('turning back at the edge of a month does not flutter', (
    tester,
  ) async {
    FeelLog.start();
    await pump(tester);

    final g = await pull(tester, 54); // just past the middle: December → Nov
    for (var i = 0; i < 6; i++) {
      await g.moveBy(Offset(i.isEven ? -6 : 6, 0));
      await tester.pump(const Duration(milliseconds: 8));
    }

    expect(steps, [-1], reason: 'a wobble of 6 dp changes no month');
    await g.up();
    await tester.pumpAndSettle();
  });

  testWidgets(
    'at the present a pull to the left knocks once and goes nowhere',
    (tester) async {
      final log = FeelLog.start();
      await pump(tester);
      final rest = scale(tester);

      final g = await pull(tester, -240);
      expect(log.count(Feel.stop), 1);
      expect(log.count(Feel.detent), 0, reason: 'no month, no click');
      expect(month, DateTime(2026, 12));
      // the ruler gave a tick of play and no more
      final stuck = scale(tester);
      expect((stuck.first - rest.first).abs(), lessThan(8));
      await g.up();
      await tester.pumpAndSettle();
    },
  );

  testWidgets('a tap on a name sends the tall tick across with a click', (
    tester,
  ) async {
    final log = FeelLog.start();
    await pump(tester);
    final before = tester.getCenter(
      find.byKey(MonthRuler.tickKey(DateTime(2026, 12))),
    );

    await tester.tap(find.text('Nov'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final onTheWay = tester.getCenter(
      find.byKey(MonthRuler.tickKey(DateTime(2026, 11))),
    );
    expect(onTheWay.dx, lessThan(before.dx), reason: 'it is gliding');
    await tester.pumpAndSettle();

    final names = tester.getCenter(find.text('Nov')).dx;
    expect(
      tester.getCenter(find.byKey(MonthRuler.tickKey(DateTime(2026, 11)))).dx,
      closeTo(names, 1.5),
    );
    expect(log.played, [Feel.detent]);
  });

  testWidgets(
    'a tap that is no drag lets nothing go: no landing, no tick run',
    (tester) async {
      final log = FeelLog.start();
      await pump(tester);

      await tester.tap(find.text('Dic'));
      await tester.pumpAndSettle();

      expect(log.calls, isEmpty);
    },
  );
}
