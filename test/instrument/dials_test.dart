import 'dart:math' as math;

import 'package:budgetti/core/add_rules.dart';
import 'package:budgetti/core/feel.dart';
import 'package:budgetti/core/theme/app_theme.dart';
import 'package:budgetti/core/widgets/instrument/dials.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/feel_log.dart';

/// The two dials of the Comandi board: the knob of "in quanti" and the jog wheel
/// of the date. A finger turns them; a screen reader adjusts them.
void main() {
  const box = Size(220, 276);
  const wheelBox = Size(362, 300);

  Widget host(Widget child, Size size) => MaterialApp(
    theme: AppTheme.buildTheme(brightness: Brightness.light),
    home: Scaffold(
      body: Center(
        child: SizedBox(width: size.width, height: size.height, child: child),
      ),
    ),
  );

  group('the notch knob', () {
    Future<int> pump(WidgetTester tester, {int count = 1}) async {
      var shown = count;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => NotchKnob(
              count: shown,
              unitOf: (n) => n == 1 ? 'persona' : 'persone',
              semanticLabel: 'In quanti',
              onChanged: (n) => set(() => shown = n),
            ),
          ),
          box,
        ),
      );
      return shown;
    }

    Offset at(WidgetTester tester, int notch) {
      final centre =
          tester.getTopLeft(find.byType(NotchKnob)) + NotchKnob.centreOf(box);
      final a = splitAngle(notch) * math.pi / 180;
      return centre + Offset(85 * math.sin(a), -85 * math.cos(a)); // the rim
    }

    testWidgets('shows how many, and what it counts', (tester) async {
      await pump(tester, count: 3);

      expect(find.text('3'), findsOneWidget);
      expect(find.text('persone'), findsOneWidget);
    });

    testWidgets('one is a person, not "1 persone"', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester);

      expect(find.text('persona'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('In quanti')).value,
        '1 persona',
      );
      handle.dispose();
    });

    testWidgets('a finger on the rim sets the notch it touches', (
      tester,
    ) async {
      await pump(tester);

      await tester.tapAt(at(tester, 5));
      await tester.pump();
      expect(find.text('5'), findsOneWidget);

      await tester.tapAt(at(tester, 2));
      await tester.pump();
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('dragging round the rim follows the finger', (tester) async {
      await pump(tester);
      final gesture = await tester.startGesture(at(tester, 1));
      for (var n = 2; n <= 7; n++) {
        await gesture.moveTo(at(tester, n));
        await tester.pump();
      }
      await gesture.up();
      await tester.pump();

      expect(find.text('7'), findsOneWidget);
    });

    testWidgets(
      'a finger sliding past the last notch by the bottom stays on it',
      (tester) async {
        await pump(tester, count: 8);
        final centre =
            tester.getTopLeft(find.byType(NotchKnob)) + NotchKnob.centreOf(box);
        Offset deg(double d) {
          final a = d * math.pi / 180;
          return centre + Offset(85 * math.sin(a), -85 * math.cos(a));
        }

        final gesture = await tester.startGesture(at(tester, 8));
        // Round the bottom: right of it, under it, left of it (the unused quarter).
        for (final d in [150.0, 175.0, -175.0, -150.0]) {
          await gesture.moveTo(deg(d));
          await tester.pump();
        }
        expect(find.text('8'), findsOneWidget, reason: 'no notch down there');

        await gesture.moveTo(at(tester, 1)); // the lower left notch is a notch
        await tester.pump();
        await gesture.up();
        expect(find.text('1'), findsOneWidget);
      },
    );

    testWidgets('a touch in the middle of the face changes nothing', (
      tester,
    ) async {
      await pump(tester, count: 4);

      await tester.tapAt(
        tester.getTopLeft(find.byType(NotchKnob)) + NotchKnob.centreOf(box),
      );
      await tester.pump();

      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('each notch is a click, a little higher for a higher notch', (
      tester,
    ) async {
      final log = FeelLog.start();
      await pump(tester);

      await tester.tapAt(at(tester, 3));
      await tester.pump();
      await tester.tapAt(at(tester, 6));
      await tester.pump();

      expect(log.played, [Feel.detent, Feel.detent]);
      expect(
        [for (final c in log.calls) c['pitch']! as double],
        [closeTo(1.0, 0.001), closeTo(1.06, 0.001)],
      );
    });

    testWidgets('touching the notch it is on clicks nothing', (tester) async {
      final log = FeelLog.start();
      await pump(tester, count: 4);

      await tester.tapAt(at(tester, 4));
      await tester.pump();

      expect(log.calls, isEmpty);
    });

    testWidgets('the pointer swings to its notch, past it and back', (
      tester,
    ) async {
      await pump(tester);

      await tester.tapAt(at(tester, 5));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 110));
      final swinging = tester.widget<CustomPaint>(
        find.descendant(
          of: find.byType(NotchKnob),
          matching: find.byType(CustomPaint),
        ),
      );
      expect(swinging.painter, isNotNull);
      await tester.pumpAndSettle();
      // at rest it is exactly on the notch: a second tap changes nothing
      await tester.tapAt(at(tester, 5));
      await tester.pump();
      expect(find.text('5'), findsOneWidget);
    });

    testWidgets('a finger pushed into the unused quarter knocks once at the '
        'end', (tester) async {
      final log = FeelLog.start();
      await pump(tester, count: 8);
      final centre =
          tester.getTopLeft(find.byType(NotchKnob)) + NotchKnob.centreOf(box);
      Offset deg(double d) {
        final a = d * math.pi / 180;
        return centre + Offset(85 * math.sin(a), -85 * math.cos(a));
      }

      final gesture = await tester.startGesture(at(tester, 8));
      for (final d in [150.0, 165.0, 180.0, -170.0, -160.0]) {
        await gesture.moveTo(deg(d));
        await tester.pump();
      }

      expect(log.played, [Feel.stop], reason: 'one push, one knock');
      await gesture.up();
    });

    testWidgets('a screen reader adjusts it up and down, within the eight', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pump(tester, count: 8);
      final knob = find.semantics.byLabel('In quanti');

      expect(
        tester.getSemantics(find.bySemanticsLabel('In quanti')).value,
        '8 persone',
      );
      tester.semantics.performAction(knob, SemanticsAction.increase);
      await tester.pump();
      expect(find.text('8'), findsOneWidget, reason: 'nine does not exist');

      tester.semantics.performAction(knob, SemanticsAction.decrease);
      await tester.pump();
      expect(find.text('7'), findsOneWidget);
      handle.dispose();
    });
  });

  group('the jog wheel', () {
    final today = DateTime(2026, 12, 14, 9);
    final first = DateTime(2020);

    late DateTime shown;

    Future<void> pump(WidgetTester tester, {DateTime? date}) async {
      shown = date ?? today;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => JogWheel(
              date: shown,
              first: first,
              last: today,
              labelOf: (d) => '${d.day}',
              title: 'Titolo',
              subtitle: 'Sotto',
              semanticLabel: 'Data',
              onChanged: (d) => set(() => shown = d),
            ),
          ),
          wheelBox,
        ),
      );
    }

    Offset rim(WidgetTester tester, double degrees) {
      final centre =
          tester.getTopLeft(find.byType(JogWheel)) +
          JogWheel.centreOf(wheelBox);
      final a = degrees * math.pi / 180;
      return centre + Offset(60 * math.sin(a), -60 * math.cos(a));
    }

    /// A finger turning clockwise through [steps] of [each] degrees, one event
    /// every [every].
    Future<void> turn(
      WidgetTester tester, {
      required int steps,
      required double each,
      Duration every = const Duration(milliseconds: 100),
    }) async {
      var t = Duration.zero;
      final gesture = await tester.startGesture(rim(tester, 0));
      for (var i = 1; i <= steps; i++) {
        t += every;
        await gesture.moveTo(rim(tester, i * each), timeStamp: t);
        await tester.pump();
      }
      await gesture.up();
      await tester.pump();
    }

    testWidgets('says what the day is, and what is round it', (tester) async {
      await pump(tester);

      expect(find.text('Titolo'), findsOneWidget);
      expect(find.text('Sotto'), findsOneWidget);
    });

    testWidgets('a slow turn clockwise goes back a day per notch', (
      tester,
    ) async {
      await pump(tester);

      // 3 notches of 6 degrees, a hundred milliseconds apart: 60 degrees a second.
      await turn(tester, steps: 3, each: 6.1);

      expect(shown, DateTime(2026, 12, 11, 9));
    });

    testWidgets('anticlockwise goes forward, never past today', (tester) async {
      await pump(tester, date: DateTime(2026, 12, 9, 9));

      await turn(tester, steps: 3, each: -6.1);
      expect(shown, DateTime(2026, 12, 12, 9));

      await turn(tester, steps: 6, each: -6.1);
      expect(shown, today, reason: 'the future is not reachable');
    });

    testWidgets('a finger crossing the middle of the face jumps nothing', (
      tester,
    ) async {
      await pump(tester);
      final centre =
          tester.getTopLeft(find.byType(JogWheel)) +
          JogWheel.centreOf(wheelBox);

      final gesture = await tester.startGesture(rim(tester, 0));
      await gesture.moveTo(centre, timeStamp: const Duration(milliseconds: 50));
      await tester.pump();
      // Out the other side: half a turn as the angle goes, none as the finger.
      await gesture.moveTo(
        rim(tester, 180),
        timeStamp: const Duration(milliseconds: 100),
      );
      await tester.pump();
      await gesture.up();
      await tester.pump();

      expect(shown, today);
    });

    testWidgets('two events in one frame turn two notches', (tester) async {
      await pump(tester, date: DateTime(2026, 12, 12, 9));

      final gesture = await tester.startGesture(rim(tester, 0));
      await gesture.moveTo(
        rim(tester, 6.1),
        timeStamp: const Duration(milliseconds: 100),
      );
      await gesture.moveTo(
        rim(tester, 12.2),
        timeStamp: const Duration(milliseconds: 200),
      ); // no frame between them
      await tester.pump();
      await gesture.up();
      await tester.pump();

      expect(shown, DateTime(2026, 12, 10, 9));
    });

    testWidgets('a quick turn jumps a week at a time', (tester) async {
      await pump(tester, date: DateTime(2026, 12, 14, 9));

      // 12 degrees every 10 ms: 1200 degrees a second, two notches an event.
      await turn(
        tester,
        steps: 2,
        each: 12,
        every: const Duration(milliseconds: 10),
      );

      expect(
        today.difference(shown).inDays,
        greaterThanOrEqualTo(7),
        reason: 'a week, at least',
      );
    });

    testWidgets('a day is a click', (tester) async {
      final log = FeelLog.start();
      await pump(tester, date: DateTime(2026, 12, 8, 9));

      await turn(tester, steps: 3, each: -6.1); // slow, anticlockwise: forward

      expect(log.played, [Feel.detent, Feel.detent, Feel.detent]);
    });

    testWidgets('a week, for a quick finger, is a heavier click', (
      tester,
    ) async {
      final log = FeelLog.start();
      await pump(tester, date: DateTime(2026, 12, 1, 9));

      await turn(
        tester,
        steps: 2,
        each: -12,
        every: const Duration(milliseconds: 10),
      );

      expect(log.played.first, Feel.land);
      expect(shown.difference(DateTime(2026, 12, 1, 9)).inDays, greaterThan(6));
    });

    testWidgets('at today it knocks once however long the finger pushes', (
      tester,
    ) async {
      final log = FeelLog.start();
      await pump(tester); // already on the last day

      await turn(tester, steps: 8, each: -6.1);

      expect(log.played, [Feel.stop]);
      expect(shown, today);
    });

    testWidgets('a screen reader moves it a day at a time', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, date: DateTime(2026, 12, 12, 9));
      final wheel = find.semantics.byLabel('Data');

      expect(
        tester.getSemantics(find.bySemanticsLabel('Data')).value,
        'Titolo',
      );
      tester.semantics.performAction(wheel, SemanticsAction.increase);
      await tester.pump();
      expect(shown, DateTime(2026, 12, 13, 9));

      tester.semantics.performAction(wheel, SemanticsAction.decrease);
      await tester.pump();
      tester.semantics.performAction(wheel, SemanticsAction.decrease);
      await tester.pump();
      expect(shown, DateTime(2026, 12, 11, 9));
      handle.dispose();
    });
  });
}
