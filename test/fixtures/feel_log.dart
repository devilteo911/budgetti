import 'package:budgetti/core/feel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// What the phone was asked to play, in order: the `feel` index of every
/// `budgetti/feel` call, so a test can say "a notch, a notch, a knock".
class FeelLog {
  FeelLog._(this.calls);

  final List<Map<Object?, Object?>> calls;

  /// The feelings, by name, in the order they were asked for.
  List<Feel> get played => [
    for (final c in calls) Feel.values[c['feel']! as int],
  ];

  int count(Feel f) => played.where((p) => p == f).length;

  /// Listens to the channel for the rest of the test. The clock stands still at
  /// one reading per call, a second apart, so the rate limit never eats a call
  /// the test means to count; [Feel.reset] puts everything back afterwards.
  static FeelLog start() {
    Feel.reset();
    var now = 0;
    Feel.clock = () => now += 1000;
    final log = FeelLog._([]);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('budgetti/feel'), (
          call,
        ) async {
          if (call.method == 'play') {
            log.calls.add(Map<Object?, Object?>.from(call.arguments as Map));
          }
          return null;
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('budgetti/feel'), null);
      Feel.reset();
    });
    return log;
  }
}
