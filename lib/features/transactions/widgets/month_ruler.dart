import 'package:budgetti/core/theme/strumento.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// The month ruler of Movimenti: a scale of ticks with a month's name under
/// every fifth one, the chosen month on a tall dark tick and in bold. A tap on a
/// name chooses that month; a swipe moves one month, the way a ruler is dragged.
/// Which months it shows, and that none is after today, is `rulerMonths` /
/// `stepMonth` in `models/period.dart`. With fewer than five names (the years
/// of a Partita IVA that opened last year) the scale is not stretched: each name
/// gets its own group of five ticks at the same spacing, the first group at the
/// left edge and the last at the right one.
class MonthRuler extends StatelessWidget {
  const MonthRuler({
    super.key,
    required this.months,
    required this.selected,
    required this.onSelect,
    required this.onStep,
    this.nameOf,
    this.fullOf,
  });

  /// The tick of a month's name, so tests can read the chosen one.
  static Key tickKey(DateTime month) =>
      ValueKey('month-tick-${month.year}-${month.month}');

  static const int _ticks = 25;
  static const int _first = 2;
  static const int _every = 5;
  static const double _nameWidth = 56;
  static const double _height = 50;

  final List<DateTime> months;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  /// +1 or −1: the swipe's direction in months (the caller keeps it in range).
  final ValueChanged<int> onStep;

  /// What a tick is called, and what a screen reader says of it: a month's
  /// name by default. Statistiche's year ruler is the same scale with years
  /// (a [months] entry per year).
  final String Function(DateTime month, String locale)? nameOf;
  final String Function(DateTime month, String locale)? fullOf;

  /// "ago" → "Ago", "Aug" → "Aug".
  static String label(DateTime month, String locale) =>
      toBeginningOfSentenceCase(
        DateFormat.MMM(locale).format(month),
        locale,
      ).replaceAll('.', '');

  /// The tick of the chosen name, −1 when none is chosen: the middle one of its
  /// group of five, in either layout.
  static int _chosenTick(int at) => at < 0 ? -1 : _first + _every * at;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final locale = Localizations.localeOf(context).toString();
    final pale = t.soft.withValues(alpha: 0.3);
    final chosen = [
      for (final m in months)
        m.year == selected.year && m.month == selected.month,
    ];
    final at = chosen.indexOf(true);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v.abs() > 200) onStep(v > 0 ? -1 : 1);
      },
      child: SizedBox(
        height: _height,
        child: LayoutBuilder(
          builder: (context, box) {
            // the centre of every tick and of every name: five names (the
            // scale of Movimenti) on one grid of 25 ticks; fewer, a group of
            // five ticks under each, the name on the middle one
            final n = months.length;
            final full = n >= _every;
            final gap = (box.maxWidth - 1) / (_ticks - 1);
            double grid(int i) => 0.5 + i * gap;
            final span = (_every - 1) * gap;
            final names = [
              for (var k = 0; k < n; k++)
                full
                    ? grid(_first + _every * k)
                    : n == 1
                    ? box.maxWidth / 2
                    : 0.5 + span / 2 + k * (box.maxWidth - 1 - span) / (n - 1),
            ];
            final ticks = full
                ? [for (var i = 0; i < _ticks; i++) grid(i)]
                : [
                    for (final c in names)
                      for (var j = -_first; j <= _first; j++) c + j * gap,
                  ];
            return Stack(
              children: [
                for (var i = 0; i < ticks.length; i++)
                  Positioned(
                    left: ticks[i] - (i == _chosenTick(at) ? 1 : 0.5),
                    top: 0,
                    child: ColoredBox(
                      key: i == _chosenTick(at)
                          ? tickKey(months[at])
                          : null,
                      color: i == _chosenTick(at) ? t.ink : pale,
                      child: SizedBox(
                        width: i == _chosenTick(at) ? 2 : 1,
                        height: i == _chosenTick(at) ? 14 : 8,
                      ),
                    ),
                  ),
                for (var i = 0; i < n; i++)
                  Positioned(
                    left: names[i] - _nameWidth / 2,
                    top: 0,
                    child: _Name(
                      text: (nameOf ?? label)(months[i], locale),
                      full: fullOf == null
                          ? DateFormat.yMMMM(locale).format(months[i])
                          : fullOf!(months[i], locale),
                      chosen: chosen[i],
                      onTap: () => onSelect(months[i]),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Name extends StatelessWidget {
  const _Name({
    required this.text,
    required this.full,
    required this.chosen,
    required this.onTap,
  });

  final String text;
  final String full;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Semantics(
      button: true,
      selected: chosen,
      label: full,
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: SizedBox(
          width: MonthRuler._nameWidth,
          height: 48,
          child: Align(
            alignment: const Alignment(0, 0.06),
            child: Text(
              text,
              style: StrumentoText.detail.copyWith(
                color: chosen ? t.ink : t.soft,
                fontWeight: chosen ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
