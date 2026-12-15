import 'dart:math' as math;

import 'package:budgetti/core/feel.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// The month ruler of Movimenti: a scale of ticks with a month's name under
/// every fifth one, the chosen month on a tall dark tick and in bold. A tap on a
/// name chooses that month, with the dark tick gliding across to it.
///
/// It is also a tape to pull: a finger dragging along it carries the scale, the
/// ticks run under the finger (right is back in time, as a ruler is dragged) and
/// each one that passes is a tick of [Feel.scrub]; a month changes once the
/// finger has gone past the middle of its span, with a firmer click, and the
/// names glide to their new places. Let go, the scale settles on its marks. At
/// either end of the road ([onStep] changes nothing) the ruler stops with a knock
/// and no longer moves. A quick flick that did not travel a month still steps one.
/// Which months it shows, and that none is after today, is `rulerMonths` /
/// `stepMonth` in `models/period.dart`. With fewer than five names (the years
/// of a Partita IVA that opened last year) the scale is not stretched: each name
/// gets its own group of five ticks at the same spacing, the first group at the
/// left edge and the last at the right one; those ticks do not run.
class MonthRuler extends StatefulWidget {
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

  /// How far past the middle of a month's span a finger must be before the month
  /// changes, so a finger turning back at the edge does not flutter between two.
  static const double _hold = 0.6;

  final List<DateTime> months;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  /// +1 or −1: how the drag steps, in months (the caller keeps it in range).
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
  State<MonthRuler> createState() => _MonthRulerState();
}

class _MonthRulerState extends State<MonthRuler>
    with SingleTickerProviderStateMixin {
  static const _glide = Duration(milliseconds: 160);
  static const _flick = 200.0;

  /// The finger's travel since it touched, in months (right is positive), and
  /// how many of them the caller has taken as steps.
  double _x = 0;
  int _taken = 0;
  int _steps = 0;

  /// A step was asked for and the caller has not shown it yet: the next one
  /// would be worked out from the month it still has.
  bool _waiting = false;
  bool _dragging = false;

  /// The direction of travel the caller refused (the ruler is at its end), or 0.
  int _refused = 0;
  int _mark = 0;

  /// How far the ticks are from their marks, in pixels (−gap/2…gap/2).
  double _shift = 0;
  double _shiftFrom = 0;
  late final AnimationController _settle;

  @override
  void initState() {
    super.initState();
    _settle =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 140),
        )..addListener(
          () => setState(
            () => _shift =
                _shiftFrom * (1 - Curves.easeOut.transform(_settle.value)),
          ),
        );
  }

  @override
  void dispose() {
    _settle.dispose();
    super.dispose();
  }

  void _start() {
    _dragging = true;
    _settle.stop();
    _x = 0;
    _taken = 0;
    _steps = 0;
    _refused = 0;
    _mark = 0;
  }

  /// Takes a step of [d] months the caller may refuse: if the chosen month is the
  /// same a frame later, the ruler is at its end.
  void _step(int d) {
    final was = widget.selected;
    _taken -= d; // right is positive
    _steps++;
    _waiting = true;
    widget.onStep(d);
    // the click comes with the month, a frame on: the caller may refuse
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _waiting = false;
      if (!mounted) return;
      if (widget.selected != was) {
        Feel.detent.play();
        return;
      }
      _taken += d;
      _refused = -d;
      Feel.stop.play();
    });
  }

  void _drag(double dx, double gap) {
    final monthWidth = MonthRuler._every * gap;
    if (_refused != 0 && dx.sign == _refused) {
      // the end of the road: a tick of give, no more
      _x = math.min(math.max(_x + dx / monthWidth, _taken - 0.2), _taken + 0.2);
    } else {
      _refused = 0;
      _x += dx / monthWidth;
    }
    final over = _x - _taken;
    if (_waiting) {
      // the travel is kept; the step follows once the month is shown
    } else if (over >= MonthRuler._hold) {
      _step(-1);
    } else if (over <= -MonthRuler._hold) {
      _step(1);
    }
    final marks = _x * MonthRuler._every;
    final near = marks.round();
    if (near != _mark) {
      _mark = near;
      Feel.scrub.play();
    }
    setState(() => _shift = (marks - near) * gap);
  }

  void _release(double velocity) {
    if (!_dragging) return; // a tap that won the arena is cancelled too
    _dragging = false;
    // a flick that did not travel a month is a step all the same
    if (_steps == 0 && velocity.abs() > _flick) _step(velocity > 0 ? -1 : 1);
    _shiftFrom = _shift;
    _settle.forward(from: 0);
    Feel.land.play();
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final locale = Localizations.localeOf(context).toString();
    final pale = t.soft.withValues(alpha: 0.3);
    final months = widget.months;
    final chosen = [
      for (final m in months)
        m.year == widget.selected.year && m.month == widget.selected.month,
    ];
    final at = chosen.indexOf(true);
    return LayoutBuilder(
      builder: (context, box) {
        // the centre of every tick and of every name: five names (the
        // scale of Movimenti) on one grid of 25 ticks; fewer, a group of
        // five ticks under each, the name on the middle one
        final n = months.length;
        final full = n >= MonthRuler._every;
        final gap = (box.maxWidth - 1) / (MonthRuler._ticks - 1);
        double grid(int i) => 0.5 + i * gap;
        final span = (MonthRuler._every - 1) * gap;
        final names = [
          for (var k = 0; k < n; k++)
            full
                ? grid(MonthRuler._first + MonthRuler._every * k)
                : n == 1
                ? box.maxWidth / 2
                : 0.5 + span / 2 + k * (box.maxWidth - 1 - span) / (n - 1),
        ];
        final ticks = full
            ? [for (var i = 0; i < MonthRuler._ticks; i++) grid(i)]
            : [
                for (final c in names)
                  for (var j = -MonthRuler._first; j <= MonthRuler._first; j++)
                    c + j * gap,
              ];
        final chosenAt = MonthRuler._chosenTick(at);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: (_) => _start(),
          onHorizontalDragUpdate: (d) => _drag(d.delta.dx, gap),
          onHorizontalDragEnd: (d) => _release(d.primaryVelocity ?? 0),
          onHorizontalDragCancel: () => _release(0),
          child: SizedBox(
            height: MonthRuler._height,
            child: ClipRect(
              child: Stack(
                children: [
                  // the scale: it runs under the finger, one more tick at either
                  // end so there is never a gap while it does
                  for (final x in ticks)
                    Positioned(
                      left: x - 0.5 + (full ? _shift : 0),
                      top: 0,
                      child: ColoredBox(
                        color: pale,
                        child: const SizedBox(width: 1, height: 8),
                      ),
                    ),
                  if (full)
                    for (final x in [grid(-1), grid(MonthRuler._ticks)])
                      Positioned(
                        left: x - 0.5 + _shift,
                        top: 0,
                        child: ColoredBox(
                          color: pale,
                          child: const SizedBox(width: 1, height: 8),
                        ),
                      ),
                  if (at >= 0)
                    AnimatedPositioned(
                      duration: _glide,
                      curve: Curves.easeOutCubic,
                      left: ticks[chosenAt] - 1,
                      top: 0,
                      child: ColoredBox(
                        key: MonthRuler.tickKey(months[at]),
                        color: t.ink,
                        child: const SizedBox(width: 2, height: 14),
                      ),
                    ),
                  for (var i = 0; i < n; i++)
                    AnimatedPositioned(
                      key: ValueKey(months[i]),
                      duration: _glide,
                      curve: Curves.easeOutCubic,
                      left: names[i] - MonthRuler._nameWidth / 2,
                      top: 0,
                      child: _Name(
                        text: (widget.nameOf ?? MonthRuler.label)(
                          months[i],
                          locale,
                        ),
                        full: widget.fullOf == null
                            ? DateFormat.yMMMM(locale).format(months[i])
                            : widget.fullOf!(months[i], locale),
                        chosen: chosen[i],
                        onTap: () {
                          if (!chosen[i]) Feel.detent.play();
                          widget.onSelect(months[i]);
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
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
