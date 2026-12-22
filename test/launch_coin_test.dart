import 'package:budgetti/core/feel.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/widgets/instrument/tick_ruler.dart';
import 'package:budgetti/core/widgets/launch_coin.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/feel_log.dart';

const _ruler = Center(
  child: SizedBox(
    width: 300,
    child: TickRuler(count: 31, filled: 22, weekly: true, markerAt: 22 / 31),
  ),
);

Future<void> _open(
  WidgetTester tester, {
  Widget home = _ruler,
  bool still = false,
  GlobalKey<NavigatorState>? navigator,
}) => tester.pumpWidget(
  MaterialApp(
    navigatorKey: navigator,
    theme: AppTheme.buildTheme(brightness: Brightness.light),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: still),
      child: LaunchCoin(child: child!),
    ),
    home: Scaffold(body: home),
  ),
);

LaunchCoinPainter _painter(WidgetTester tester) =>
    tester.widget<CustomPaint>(find.byKey(LaunchCoin.paintKey)).painter!
        as LaunchCoinPainter;

void main() {
  testWidgets('the slot starts as the splash mark and lands on "oggi"', (
    tester,
  ) async {
    final log = FeelLog.start();
    await _open(tester);
    final size = tester.getSize(find.byKey(LaunchCoin.paintKey));
    // 7 x 54 units of a 108 grid drawn 288 wide
    final start = _painter(tester).slotRect(size);
    expect(start.width, closeTo(7 * 288 / 108, 0.01));
    expect(start.center.dx, closeTo(size.width / 2 - 13 * 288 / 108, 0.01));
    expect(LaunchCoin.keyRise.value, 0);
    expect(log.played, isEmpty);

    await tester.pump(); // the clock's first tick
    await tester.pump(const Duration(milliseconds: 500));
    expect(log.played, [Feel.coin]);
    await tester.pump(); // the ruler is there: no wait
    await tester.pump(); // the clock goes on
    await tester.pump(const Duration(milliseconds: 579));
    final end = _painter(tester).slotRect(size);
    final needle = tester.getRect(find.byKey(TickRuler.markerKey));
    expect(end.left, closeTo(needle.left, 0.01));
    expect(end.top, closeTo(needle.top, 0.01));
    expect(end.size, needle.size);

    await tester.pumpAndSettle();
    expect(find.byKey(LaunchCoin.paintKey), findsNothing);
    expect(LaunchCoin.keyRise.value, 1);
    expect(log.played, [Feel.coin]);
  });

  testWidgets('the slot waits for a ruler that comes late', (tester) async {
    final ready = ValueNotifier(false);
    addTearDown(ready.dispose);
    await _open(
      tester,
      home: ValueListenableBuilder(
        valueListenable: ready,
        builder: (_, on, __) => on ? _ruler : const SizedBox(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(_painter(tester).thin, 0);
    ready.value = true;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(_painter(tester).needle, isNotNull);
    expect(_painter(tester).thin, greaterThan(0));
    await tester.pumpAndSettle();
    expect(find.byKey(LaunchCoin.paintKey), findsNothing);
  });

  testWidgets('with no ruler, or one under another screen, the slot fades', (
    tester,
  ) async {
    await _open(tester, home: const SizedBox());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(_painter(tester).thin, greaterThan(0));
    expect(_painter(tester).needle, isNull);
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox());
    final navigator = GlobalKey<NavigatorState>();
    await _open(tester, navigator: navigator);
    navigator.currentState!.push(
      PageRouteBuilder<void>(
        opaque: false,
        pageBuilder: (_, __, ___) => const SizedBox(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(_painter(tester).thin, greaterThan(0));
    expect(find.byKey(TickRuler.markerKey), findsOneWidget);
    expect(_painter(tester).needle, isNull);
    await tester.pumpAndSettle();
  });

  testWidgets('the app takes touches while it opens', (tester) async {
    var taps = 0;
    await _open(
      tester,
      home: Center(
        child: TextButton(onPressed: () => taps++, child: const Text('x')),
      ),
    );
    await tester.tap(find.text('x'));
    expect(taps, 1);
    await tester.pumpAndSettle();
  });

  testWidgets('animations off: nothing moves, nothing clicks', (tester) async {
    final log = FeelLog.start();
    await _open(tester, still: true);
    expect(find.byKey(LaunchCoin.paintKey), findsNothing);
    expect(LaunchCoin.keyRise.value, 1);
    await tester.pumpAndSettle();
    expect(log.played, isEmpty);
  });
}
