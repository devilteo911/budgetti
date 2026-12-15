import 'dart:math' as math;

import 'package:budgetti/core/stats_rules.dart' show MonthFlow;
import 'package:budgetti/core/theme/strumento.dart';
import 'package:flutter/material.dart';

/// The charts of Statistiche, drawn on a canvas in the neutral tokens: the ink,
/// the soft grey, the lamp. No category colour, no colour ramp.

TextPainter _text(String text, TextStyle style, {double? maxWidth}) =>
    TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: maxWidth ?? double.infinity);

/// A label that stays legible when a line runs through it: the sheet's own
/// colour drawn round the glyphs first.
void _paintLabel(Canvas canvas, TextPainter p, Offset at, Color halo) {
  final span = p.text! as TextSpan;
  final st = span.style!;
  TextPainter(
      text: TextSpan(
        text: span.text,
        style: TextStyle(
          fontFamily: st.fontFamily,
          fontSize: st.fontSize,
          fontWeight: st.fontWeight,
          letterSpacing: st.letterSpacing,
          height: st.height,
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..strokeJoin = StrokeJoin.round
            ..color = halo,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )
    ..layout()
    ..paint(canvas, at);
  p.paint(canvas, at);
}

/// The bars and lines read the same grey: the ink, softened.
Color _grey(StrumentoTokens t) => t.soft.withValues(alpha: 0.72);

void _dashed(
  Canvas canvas,
  Offset a,
  Offset b,
  Paint paint,
  double dash,
  double gap,
) {
  final len = (b - a).distance;
  if (len == 0) return;
  final dir = (b - a) / len;
  for (var d = 0.0; d < len; d += dash + gap) {
    canvas.drawLine(a + dir * d, a + dir * math.min(d + dash, len), paint);
  }
}

/// A finger on a chart picks a position. Raw pointer events, as the dials: it
/// answers from the first touch, and a no-op horizontal drag wins the arena over
/// the page's sideways swipes. A finger that sets off upward or downward is the
/// page's: the reading ends and the scroll view takes the drag.
class _ScrubArea extends StatefulWidget {
  const _ScrubArea({
    required this.onTouch,
    required this.onEnd,
    required this.child,
  });

  final ValueChanged<Offset> onTouch;
  final VoidCallback onEnd;
  final Widget child;

  @override
  State<_ScrubArea> createState() => _ScrubAreaState();
}

class _ScrubAreaState extends State<_ScrubArea> {
  Offset? _down;
  var _scrolling = false;

  void _move(PointerMoveEvent e) {
    if (_scrolling) return;
    final d = e.localPosition - _down!;
    if (d.dy.abs() > 12 && d.dy.abs() > d.dx.abs()) {
      _scrolling = true;
      widget.onEnd();
      return;
    }
    widget.onTouch(e.localPosition);
  }

  void _end(PointerEvent _) {
    _scrolling = false;
    widget.onEnd();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.opaque,
    onPointerDown: (e) {
      _down = e.localPosition;
      _scrolling = false;
      widget.onTouch(e.localPosition);
    },
    onPointerMove: _move,
    onPointerUp: _end,
    onPointerCancel: _end,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragUpdate: (_) {},
      child: widget.child,
    ),
  );
}

/// The cumulative line of a month: this month's solid, the month before's grey,
/// the budget dashed, the pace dotted to the end of the month. A finger on it
/// picks a day ([onScrub], null when the finger lifts); the reading follows.
class CumulativeChart extends StatelessWidget {
  const CumulativeChart({
    super.key,
    required this.days,
    required this.current,
    required this.previous,
    required this.onScrub,
    required this.semanticLabel,
    this.budget,
    this.projection,
    this.projectionLit = false,
    this.scrub,
    this.budgetLabel,
    this.forecastLabel,
    this.previousLabel,
    this.currentLabel,
  });

  static const height = 204.0;

  /// The chart, so a test can put a finger on it.
  static const chartKey = Key('stats-chart');

  /// Days in the month: the width of the scale.
  final int days;

  /// The running total of the month, one value a day up to the reading day.
  final List<double> current;

  /// The month before's running total, all of it.
  final List<double> previous;
  final double? budget;
  final double? projection;

  /// Whether the dot at the end of the pace is the lamp's orange.
  final bool projectionLit;

  /// The day a finger is on, null when none.
  final int? scrub;
  final ValueChanged<int?> onScrub;
  final String semanticLabel;
  final String? budgetLabel;
  final String? forecastLabel;
  final String? previousLabel;

  /// Under the dot at the reading day; not drawn while a finger is on the chart.
  final String? currentLabel;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Semantics(
      label: semanticLabel,
      container: true,
      child: SizedBox(
        key: chartKey,
        height: height,
        child: LayoutBuilder(
          builder: (context, box) {
            void touch(Offset p) {
              final day = days <= 1
                  ? 1
                  : (p.dx / box.maxWidth * (days - 1)).round() + 1;
              onScrub(day.clamp(1, math.max(1, current.length)));
            }

            // Raw pointer events, as the dials: the finger answers from the
            // first touch. The no-op drags win the arena over the page's scroll,
            // so a finger on the chart picks a day instead of moving the page.
            return _ScrubArea(
              onTouch: touch,
              onEnd: () => onScrub(null),
              child: CustomPaint(
                size: Size(box.maxWidth, height),
                painter: _CumulativePainter(this, t),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CumulativePainter extends CustomPainter {
  _CumulativePainter(this.c, this.t);

  final CumulativeChart c;
  final StrumentoTokens t;

  @override
  void paint(Canvas canvas, Size size) {
    const top = 22.0;
    final w = size.width;
    final h = size.height;
    var hi = 0.0;
    var lo = 0.0;
    for (final v in [
      ...c.current,
      ...c.previous,
      c.budget ?? 0,
      c.projection ?? 0,
    ]) {
      hi = math.max(hi, v);
      lo = math.min(lo, v);
    }
    if (hi - lo < 1) hi = lo + 1;
    double x(num day) => c.days <= 1 ? 0 : (day - 1) / (c.days - 1) * w;
    double y(double v) => top + (hi - v) / (hi - lo) * (h - top - 1);
    Offset at(int day, double v) => Offset(x(day), y(v));

    final grey = _grey(t);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final label = StrumentoText.label.copyWith(color: t.soft, fontSize: 13);

    // the floor: nothing spent yet
    canvas.drawLine(
      Offset(0, y(0)),
      Offset(w, y(0)),
      Paint()
        ..color = t.soft.withValues(alpha: 0.25)
        ..strokeWidth = 1,
    );

    final budget = c.budget;
    if (budget != null) {
      _dashed(
        canvas,
        Offset(0, y(budget)),
        Offset(w, y(budget)),
        Paint()
          ..color = t.soft.withValues(alpha: 0.8)
          ..strokeWidth = 1.4,
        6,
        4,
      );
      if (c.budgetLabel != null) {
        final p = _text(c.budgetLabel!, label);
        p.paint(canvas, Offset(0, y(budget) - p.height - 4));
      }
    }

    Path path(List<double> v) {
      final p = Path();
      for (var d = 1; d <= v.length; d++) {
        final o = at(d, v[d - 1]);
        d == 1 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      return p;
    }

    final last = c.current.length;
    final projection = c.projection;

    // The two labels at the right edge: the higher of the two line ends takes
    // its label above it and the lower one below, so neither sits on a line
    // (alone, the month before's goes under its end and the pace's over its dot).
    final prevEnd = c.previous.isEmpty
        ? null
        : at(c.previous.length, c.previous.last);
    final paceEnd = last > 0 && projection != null
        ? Offset(x(c.days), y(projection))
        : null;
    final prevP = prevEnd == null || c.previousLabel == null
        ? null
        : _text(c.previousLabel!, label);
    final foreP = paceEnd == null || c.forecastLabel == null
        ? null
        : _text(c.forecastLabel!, label.copyWith(color: t.ink));
    Offset prevAt(bool above) => Offset(
      math.max(0, prevEnd!.dx - prevP!.width),
      math.max(0, above ? prevEnd.dy - prevP.height - 8 : prevEnd.dy + 8),
    );
    // Over the dot, where nothing but the sheet is; or, when the month before
    // ends higher, under the dotted line (which rises to the dot), clear of it.
    Offset foreAt(bool above) {
      final left = math.max(0.0, w - foreP!.width);
      if (above) {
        return Offset(left, math.max(0.0, paceEnd!.dy - foreP.height - 8));
      }
      final from = at(last, c.current.last);
      final k = (left - from.dx) / (paceEnd!.dx - from.dx);
      final lineAtLeft = from.dy + (paceEnd.dy - from.dy) * k.clamp(0.0, 1.0);
      return Offset(left, math.max(paceEnd.dy, lineAtLeft) + 8);
    }

    final prevHigher =
        prevEnd != null && paceEnd != null && prevEnd.dy < paceEnd.dy;

    // Today's label, by the dot, while no finger is on the chart: right of it,
    // or left when the month is over and the dot sits on the edge.
    TextPainter? nowP;
    var nowAt = Offset.zero;
    if (c.scrub == null && last > 0 && c.currentLabel != null) {
      final dot = at(last, c.current.last);
      nowP = _text(
        c.currentLabel!,
        label.copyWith(color: t.ink, fontWeight: FontWeight.w600),
      );
      nowAt = Offset(
        dot.dx + 8 + nowP.width <= w ? dot.dx + 8 : dot.dx - 8 - nowP.width,
        math.min(dot.dy + 10, h - nowP.height),
      );
    }

    if (prevEnd != null) {
      canvas.drawPath(path(c.previous), line..color = grey);
      // the month before's name gives way to today's when the two would meet
      if (prevP != null &&
          (nowP == null ||
              !(nowAt & nowP.size).overlaps(prevAt(prevHigher) & prevP.size))) {
        _paintLabel(canvas, prevP, prevAt(prevHigher), t.sheet);
      }
    }
    if (last > 0 && projection != null) {
      // the pace goes on from today's dot, dotted
      final from = at(last, c.current.last);
      final to = paceEnd!;
      final dot = Paint()..color = t.ink;
      final len = (to - from).distance;
      // the last day of a month: the pace starts where it ends
      for (var d = 0.0; len > 0 && d <= len; d += 5.5) {
        canvas.drawCircle(from + (to - from) / len * d, 1.15, dot);
      }
      canvas.drawCircle(
        to,
        3.5,
        Paint()..color = c.projectionLit ? t.lamp : t.soft,
      );
      if (foreP != null) {
        _paintLabel(canvas, foreP, foreAt(!prevHigher), t.sheet);
      }
    }

    if (last > 0) {
      canvas.drawPath(path(c.current), line..color = t.ink);
    }

    final scrub = c.scrub;
    if (scrub != null && last > 0) {
      final day = scrub.clamp(1, last);
      final ruler = Paint()
        ..color = t.ink
        ..strokeWidth = 1.5;
      canvas.drawLine(Offset(x(day), 0), Offset(x(day), y(0)), ruler);
      if (c.previous.isNotEmpty) {
        final pd = day.clamp(1, c.previous.length);
        canvas.drawCircle(
          at(pd, c.previous[pd - 1]),
          3.5,
          Paint()..color = grey,
        );
      }
      canvas.drawCircle(
        at(day, c.current[day - 1]),
        4.5,
        Paint()..color = t.ink,
      );
    } else if (last > 0) {
      final dot = at(last, c.current.last);
      canvas.drawCircle(dot, 4.5, Paint()..color = t.ink);
      if (nowP != null) _paintLabel(canvas, nowP, nowAt, t.sheet);
    }
  }

  @override
  bool shouldRepaint(_CumulativePainter old) => true;
}

/// The rule under a chart that says which days it spans: "1", where today is,
/// the last day. A finger on the chart moves the middle one to its day.
class ChartAxis extends StatelessWidget {
  const ChartAxis({
    super.key,
    required this.days,
    required this.mark,
    required this.markLabel,
  });

  final int days;

  /// The day the middle label stands under; null for none (a month that is over).
  final int? mark;
  final String markLabel;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final style = StrumentoText.label.copyWith(color: t.soft);
    return SizedBox(
      height: 26,
      child: LayoutBuilder(
        builder: (context, box) {
          final m = mark;
          final at = m == null || days <= 1 ? 0.0 : (m - 1) / (days - 1);
          return Stack(
            children: [
              Positioned(left: 0, top: 8, child: Text('1', style: style)),
              Positioned(right: 0, top: 8, child: Text('$days', style: style)),
              if (m != null && m > 1 && m < days)
                Positioned(
                  left: (at * box.maxWidth - 30).clamp(16, box.maxWidth - 76),
                  width: 60,
                  top: 8,
                  child: Text(
                    markLabel,
                    textAlign: TextAlign.center,
                    style: style.copyWith(
                      color: t.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Bars on one baseline: a category's twelve months, or a month's days. The
/// [highlight] one is the ink, the others the grey; a dashed line draws the
/// [average]. With [letters] under each bar; [onScrub] (days) answers a finger.
class BarsChart extends StatelessWidget {
  const BarsChart({
    super.key,
    required this.values,
    required this.height,
    this.highlight,
    this.average,
    this.averageLabel,
    this.letters,
    this.onScrub,
    this.slots,
    this.previous,
  });

  final List<double> values;

  /// A second series drawn beside each bar, in the grey, to its left (the year
  /// before, month by month): then [values] are all the ink and [highlight] only
  /// bolds a letter. Same length as [values]; empty, the ink bars stand alone.
  final List<double>? previous;

  /// How many bars the width holds, when there are fewer [values] than that: a
  /// month's days up to today sit in the slots of the whole month, as the
  /// axis under them has it. Defaults to one slot a value.
  final int? slots;
  final double height;
  final int? highlight;
  final double? average;
  final String? averageLabel;
  final List<String>? letters;

  /// A finger on a bar (its index + 1), null when it lifts.
  final ValueChanged<int?>? onScrub;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, box) {
          Widget chart = CustomPaint(
            size: Size(box.maxWidth, height),
            painter: _BarsPainter(this, t),
          );
          if (onScrub != null) {
            void touch(Offset p) => onScrub!(
              (p.dx / box.maxWidth * (slots ?? values.length)).floor().clamp(
                    0,
                    values.length - 1,
                  ) +
                  1,
            );
            chart = _ScrubArea(
              onTouch: touch,
              onEnd: () => onScrub!(null),
              child: chart,
            );
          }
          return chart;
        },
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter(this.c, this.t);

  final BarsChart c;
  final StrumentoTokens t;

  @override
  void paint(Canvas canvas, Size size) {
    final n = c.slots ?? c.values.length;
    if (c.values.isEmpty) return;
    final lettersH = c.letters == null ? 0.0 : 26.0;
    const top = 26.0;
    final base = size.height - lettersH;
    final prev = c.previous;
    final peak = math.max(
      [...c.values, ...?prev].fold<double>(0, math.max),
      c.average ?? 0,
    );
    final slot = size.width / n;
    // a pair: two thin bars and a 2 px gap, centred in the slot
    const gap = 2.0;
    final paired = prev != null && prev.isNotEmpty;
    final barW = !paired
        ? math.min(slot * 0.55, 18.0)
        : math.min((slot * 0.7 - gap) / 2, 10.0);
    double y(double v) => peak <= 0 ? base : base - v / peak * (base - top);

    final grey = Paint()..color = _grey(t);
    final ink = Paint()..color = t.ink;
    void bar(double left, double v, Paint paint) {
      if (v <= 0) return;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(left, y(v), left + barW, base),
          topLeft: const Radius.circular(2),
          topRight: const Radius.circular(2),
        ),
        paint,
      );
    }

    for (var i = 0; i < c.values.length; i++) {
      if (!paired) {
        bar(
          slot * i + (slot - barW) / 2,
          c.values[i],
          prev != null || i == c.highlight ? ink : grey,
        );
      } else {
        final left = slot * i + (slot - 2 * barW - gap) / 2;
        bar(left, prev[i], grey);
        bar(left + barW + gap, c.values[i], ink);
      }
    }
    canvas.drawLine(
      Offset(0, base),
      Offset(size.width, base),
      Paint()
        ..color = t.soft.withValues(alpha: 0.25)
        ..strokeWidth = 1,
    );
    final avg = c.average;
    if (avg != null && avg > 0) {
      _dashed(
        canvas,
        Offset(0, y(avg)),
        Offset(size.width, y(avg)),
        Paint()
          ..color = t.ink
          ..strokeWidth = 1.4,
        6,
        4,
      );
      if (c.averageLabel != null) {
        final p = _text(
          c.averageLabel!,
          StrumentoText.label.copyWith(color: t.ink, fontSize: 13),
        );
        p.paint(canvas, Offset(0, y(avg) - p.height - 4));
      }
    }
    final letters = c.letters;
    if (letters != null) {
      for (var i = 0; i < n && i < letters.length; i++) {
        final on = i == c.highlight;
        final p = _text(
          letters[i],
          StrumentoText.label.copyWith(
            color: on ? t.ink : t.soft,
            fontWeight: on ? FontWeight.w700 : FontWeight.w400,
          ),
        );
        p.paint(canvas, Offset(slot * i + (slot - p.width) / 2, base + 8));
      }
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => true;
}

/// The year: income above the axis in grey, expenses below it in ink, on one
/// scale; a lamp-coloured dot under the letter of a month closed at a loss.
/// Only the sides [showIncome] / [showExpense] ask for are drawn.
class YearFlowChart extends StatelessWidget {
  const YearFlowChart({
    super.key,
    required this.flows,
    required this.letters,
    required this.lossMonths,
    this.showIncome = true,
    this.showExpense = true,
  });

  /// One per month of the year so far; the months after are empty.
  final List<MonthFlow> flows;

  /// The twelve narrow month names.
  final List<String> letters;
  final List<int> lossMonths;
  final bool showIncome;
  final bool showExpense;

  /// What a test finds a loss dot by.
  static Key lossKey(int month) => ValueKey('loss-dot-$month');

  static const _half = 96.0;
  static const _lettersH = 26.0;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final maxI = showIncome
        ? flows.fold<double>(0, (m, f) => math.max(m, f.income))
        : 0.0;
    final maxE = showExpense
        ? flows.fold<double>(0, (m, f) => math.max(m, f.expense))
        : 0.0;
    final k = _half / math.max(math.max(maxI, maxE), 1);
    final up = maxI * k;
    final down = maxE * k;
    final height = up + down + _lettersH + (lossMonths.isEmpty ? 0 : 12) + 8;
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, box) {
          final slot = box.maxWidth / 12;
          return Stack(
            children: [
              CustomPaint(
                size: Size(box.maxWidth, height),
                painter: _YearPainter(
                  t: t,
                  flows: flows,
                  letters: letters,
                  showIncome: showIncome,
                  showExpense: showExpense,
                  k: k,
                  up: up,
                  down: down,
                ),
              ),
              if (showIncome && showExpense)
                for (final m in lossMonths)
                  Positioned(
                    left: slot * (m - 1) + slot / 2 - 2.5,
                    top: up + down + _lettersH + 4,
                    child: DecoratedBox(
                      key: lossKey(m),
                      decoration: BoxDecoration(
                        color: t.lamp,
                        shape: BoxShape.circle,
                      ),
                      child: const SizedBox.square(dimension: 5),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _YearPainter extends CustomPainter {
  _YearPainter({
    required this.t,
    required this.flows,
    required this.letters,
    required this.showIncome,
    required this.showExpense,
    required this.k,
    required this.up,
    required this.down,
  });

  final StrumentoTokens t;
  final List<MonthFlow> flows;
  final List<String> letters;
  final bool showIncome;
  final bool showExpense;
  final double k;
  final double up;
  final double down;

  @override
  void paint(Canvas canvas, Size size) {
    final slot = size.width / 12;
    final barW = math.min(slot * 0.55, 18.0);
    final grey = Paint()..color = _grey(t);
    final ink = Paint()..color = t.ink;
    for (final f in flows) {
      final i = f.month.month - 1;
      final left = slot * i + (slot - barW) / 2;
      if (showIncome && f.income > 0) {
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTRB(left, up - f.income * k, left + barW, up),
            topLeft: const Radius.circular(2),
            topRight: const Radius.circular(2),
          ),
          grey,
        );
      }
      if (showExpense && f.expense > 0) {
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTRB(left, up + 1, left + barW, up + 1 + f.expense * k),
            bottomLeft: const Radius.circular(2),
            bottomRight: const Radius.circular(2),
          ),
          ink,
        );
      }
    }
    canvas.drawLine(
      Offset(0, up),
      Offset(size.width, up),
      Paint()
        ..color = t.soft.withValues(alpha: 0.5)
        ..strokeWidth = 1,
    );
    for (var i = 0; i < 12 && i < letters.length; i++) {
      final p = _text(letters[i], StrumentoText.label.copyWith(color: t.soft));
      p.paint(canvas, Offset(slot * i + (slot - p.width) / 2, up + down + 10));
    }
  }

  @override
  bool shouldRepaint(_YearPainter old) => true;
}
