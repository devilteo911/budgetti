import 'package:budgetti/core/theme/strumento.dart';
import 'package:flutter/material.dart';

/// A row of ticks: the first [filled] are dark (what is behind us), the next
/// [over] orange (past the limit), the rest pale (what is left), and the
/// [marker] tick is taller ("today"). A picture: the text beside it says the same.
class TickRuler extends StatelessWidget {
  const TickRuler({
    super.key,
    required this.count,
    required this.filled,
    this.over = 0,
    this.marker,
  });

  /// One tick, so tests can read it.
  static Key tickKey(int i) => ValueKey('tick-$i');

  static const double _tick = 12;
  static const double _tall = 20;
  static const double _width = 1.5;

  final int count;
  final int filled;
  final int over;
  final int? marker;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final pale = t.soft.withValues(alpha: 0.3);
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
                color: i < filled
                    ? t.ink
                    : i < filled + over
                    ? t.lamp
                    : pale,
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
