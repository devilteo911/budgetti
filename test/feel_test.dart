import 'package:budgetti/core/feel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/feel_log.dart';

/// Feel: one call, one vibration and one click, never a machine gun.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Feel', () {
    test(
      'asks the phone for the feeling, with both switches and the pitch',
      () {
        final log = FeelLog.start();

        Feel.detent.play(pitch: 1.1);

        expect(log.calls.single, {
          'feel': Feel.detent.index,
          'haptic': true,
          'sound': true,
          'pitch': 1.1,
        });
      },
    );

    test('the order of the enum is the order the phone knows', () {
      // MainActivity.kt / FeelPlayer.kt index their clicks by it
      expect(Feel.values.map((f) => f.name), [
        'scrub',
        'detent',
        'land',
        'stop',
        'coin',
      ]);
    });

    test('two of a kind closer than its gap are one', () {
      final log = FeelLog.start();
      var now = 0;
      Feel.clock = () => now;

      Feel.scrub.play();
      now += Feel.scrub.minGap - 1;
      Feel.scrub.play(); // too soon
      now += 1;
      Feel.scrub.play(); // the gap has passed

      expect(log.count(Feel.scrub), 2);
    });

    test('the gap is each feeling\'s own: a knock does not mute a tick', () {
      final log = FeelLog.start();
      var now = 0;
      Feel.clock = () => now;

      Feel.stop.play();
      Feel.scrub.play();
      Feel.detent.play();

      expect(log.played, [Feel.stop, Feel.scrub, Feel.detent]);
    });

    test('a landing is never held back', () {
      final log = FeelLog.start();
      var now = 0;
      Feel.clock = () => now;

      Feel.land.play();
      Feel.land.play();

      expect(log.count(Feel.land), 2);
    });

    test('with both switches off nothing is asked at all', () {
      final log = FeelLog.start();
      Feel.haptics = false;
      Feel.sounds = false;

      Feel.detent.play();

      expect(log.calls, isEmpty);
    });

    test('one switch off is told to the phone, which keeps the other', () {
      final log = FeelLog.start();
      Feel.sounds = false;

      Feel.detent.play();

      expect(log.calls.single['haptic'], isTrue);
      expect(log.calls.single['sound'], isFalse);
    });

    test(
      'with no channel (iOS, a test) it stands in with Flutter\'s own',
      () async {
        Feel.reset();
        var now = 0;
        Feel.clock = () => now += 1000;
        final standIns = <String>[];
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (call) async {
              if (call.method == 'HapticFeedback.vibrate') {
                standIns.add(call.arguments as String);
              }
              return null;
            });
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(SystemChannels.platform, null);
          Feel.reset();
        });

        Feel.detent
            .play(); // the channel is missing: it finds out, and stands in
        await Future<void>.delayed(const Duration(milliseconds: 20));
        Feel.land.play();
        Feel.stop.play();

        expect(standIns, [
          'HapticFeedbackType.selectionClick',
          'HapticFeedbackType.lightImpact',
          'HapticFeedbackType.mediumImpact',
        ]);
      },
    );
  });
}
