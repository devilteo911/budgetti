import 'package:budgetti/core/theme/strumento.dart';
import 'package:flutter/material.dart';

/// A row of ticks: the first [filled] are dark (what is behind us), the next
/// [over] orange (past the limit), the rest pale (what is left), and the
/// [marker] tick is taller ("today"). A picture: the text beside it says the same.
///
/// [weekly] is the finer scale of the Home's month: 1 px ticks, a longer one
/// every seventh (and the last), and "today" a 2 px line [markerAt] of the way
/// along (the end of today), not a taller tick.
class TickRuler extends StatelessWidget {
  const TickRuler({
    super.key,
    required this.count,
    required this.filled,
    this.over = 0,
    this.marker,
    this.weekly = false,
    this.markerAt,
  });

  /// One tick, so tests can read it.
  static Key tickKey(int i) => ValueKey('tick-$i');

  /// The "today" line of a [weekly] ruler.
  static const markerKey = ValueKey('tick-marker');

  static const double _tick = 12;
  static const double _tall = 20;
  static const double _width = 1.5;
  static const double _line = 26;

  final int count;
  final int filled;
  final int over;
  final int? marker;
  final bool weekly;

  /// 0..1 along the ruler; only a [weekly] ruler draws it.
  final double? markerAt;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final pale = t.soft.withValues(alpha: 0.3);
    Color colour(int i) => i < filled
        ? t.ink
        : i < filled + over
        ? t.lamp
        : pale;
    if (weekly) {
      // the line runs 21 above the ticks' baseline and 5 below it, down to the bar
      return ExcludeSemantics(
        child: SizedBox(
          height: _line,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < count; i++)
                      ColoredBox(
                        key: tickKey(i),
                        color: colour(i),
                        child: SizedBox(
                          width: 1,
                          height: i % 7 == 0 || i == count - 1 ? 12 : 7,
                        ),
                      ),
                  ],
                ),
              ),
              if (markerAt != null)
                Align(
                  alignment: Alignment(2 * markerAt! - 1, 0),
                  child: ColoredBox(
                    key: markerKey,
                    color: t.ink,
                    child: const SizedBox(width: 2, height: _line),
                  ),
                ),
            ],
          ),
        ),
      );
    }
    return ExcludeSemantics(
      child: SizedBox(
        height: _tall,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < count; i++)
              ColoredBox(
                key: tickKey(i),
                color: colour(i),
                child: SizedBox(
                  width: _width,
                  height: i == marker ? _tall : _tick,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
