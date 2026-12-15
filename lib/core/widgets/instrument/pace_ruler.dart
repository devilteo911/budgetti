import 'package:budgetti/core/home_rules.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/tick_ruler.dart';
import 'package:flutter/material.dart';

/// The month as the Home and the Budget draw it: a day ruler with "today" marked
/// (the days behind us dark), the bar of what is spent under it (dark up to the
/// even pace, orange beyond it, on a pale track) and the day labels, "1", "oggi"
/// under its tick and the last day. A picture: the text around it says the same.
class PaceRuler extends StatelessWidget {
  const PaceRuler({
    super.key,
    required this.pace,
    required this.today,
    required this.todayLabel,
  });

  final BudgetPace pace;
  final DateTime today;

  /// "oggi": the word under the day.
  final String todayLabel;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final label = StrumentoText.label.copyWith(color: t.soft);
    final days = pace.days;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: TickRuler(
            count: days,
            filled: today.day,
            weekly: true,
            markerAt: today.day / days,
          ),
        ),
        const SizedBox(height: 1),
        _Bar(pace),
        const SizedBox(height: 5),
        // "oggi" sits under its tick; on the first and the last day it takes the
        // place of the number that would be under it
        Stack(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(today.day == 1 ? '' : '1', style: label),
                Text(today.day == days ? '' : '$days', style: label),
              ],
            ),
            Align(
              alignment: Alignment(
                days > 1 ? 2 * (today.day - 1) / (days - 1) - 1 : 0,
                0,
              ),
              child: Text(
                todayLabel,
                style: label.copyWith(
                  fontWeight: FontWeight.w600,
                  color: t.ink,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// What has been spent: dark up to the pace, orange beyond it, on a pale track.
class _Bar extends StatelessWidget {
  const _Bar(this.pace);

  final BudgetPace pace;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) => ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: SizedBox(
            height: 3,
            width: box.maxWidth,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ColoredBox(color: t.soft.withValues(alpha: 0.25)),
                ),
                Positioned(
                  left: 0,
                  width: box.maxWidth * pace.spentFraction,
                  top: 0,
                  bottom: 0,
                  child: ColoredBox(color: t.lamp),
                ),
                Positioned(
                  left: 0,
                  width: box.maxWidth * pace.inPaceFraction,
                  top: 0,
                  bottom: 0,
                  child: ColoredBox(color: t.ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
