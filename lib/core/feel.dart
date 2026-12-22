import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// What the instrument's moving parts feel and sound like: one call is one
/// vibration and one tick of sound, played together so they cannot drift apart.
///
/// Five feelings, each for one moment, four of them of a gesture (the study is `docs/design/feedback/studio-vibrazioni-e-suoni.md`):
///
/// * [scrub]  a mark of a scale passing under the finger (the month ruler);
/// * [detent] a notch: the knob's, a day of the wheel, a segment's edge;
/// * [land]   a thumb or a pointer settling into its place, the finger lifted;
/// * [stop]   the end of the travel: nothing more to turn;
/// * [coin]   the coin going into its slot when the app opens.
///
/// Android plays them through `budgetti/feel` (`MainActivity.kt`: the phone's
/// own tick effects and a [SoundPool] of five short clicks that follows the
/// ringer). Anywhere else (iOS, a test) there is no channel and a vibration of
/// Flutter's own stands in, with no sound.
enum Feel {
  scrub(35),
  detent(45),
  land(0),
  stop(150),
  coin(0);

  /// [minGap] is the fewest milliseconds between two of the same: a finger
  /// quicker than that would turn a series of clicks into one buzz.
  const Feel(this.minGap);

  final int minGap;

  /// Settings → Aspetto. Both default on: the phone's own touch-feedback setting
  /// and the ringer mode silence them on their side too.
  static bool haptics = true;
  static bool sounds = true;

  static const _channel = MethodChannel('budgetti/feel');
  static bool _native = true;
  static final _last = <Feel, int>{};
  static final _watch = Stopwatch()..start();

  /// The clock the rate limit reads, in milliseconds; a test sets its own.
  @visibleForTesting
  static int Function() clock = () => _watch.elapsedMilliseconds;

  /// A test's way back to a phone that has just started.
  @visibleForTesting
  static void reset() {
    _native = true;
    _last.clear();
    clock = () => _watch.elapsedMilliseconds;
    haptics = true;
    sounds = true;
  }

  /// [pitch] 1 is the sound as recorded; a notch higher up a dial may play a
  /// little higher, as the clicks of a rotary switch do.
  void play({double pitch = 1}) {
    if (!haptics && !sounds) return;
    final now = clock();
    final before = _last[this];
    if (before != null && now - before < minGap) return;
    _last[this] = now;
    if (!_native) {
      if (haptics) _fallback();
      return;
    }
    _channel
        .invokeMethod<void>('play', {
          'feel': index,
          'haptic': haptics,
          'sound': sounds,
          'pitch': pitch,
        })
        .catchError((Object _) {
          // No channel (iOS, a test): stand in from now on.
          _native = false;
          if (haptics) _fallback();
        }, test: (e) => e is MissingPluginException);
  }

  void _fallback() => switch (this) {
    scrub || detent => HapticFeedback.selectionClick(),
    land => HapticFeedback.lightImpact(),
    stop || coin => HapticFeedback.mediumImpact(),
  };
}
