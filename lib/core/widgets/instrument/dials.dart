import 'dart:math' as math;

import 'package:budgetti/core/add_rules.dart';
import 'package:budgetti/core/feel.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:flutter/material.dart';

/// Degrees clockwise from the top (−180…180) of [point] seen from [centre].
double _clockwise(Offset centre, Offset point) {
  final d = point - centre;
  return math.atan2(d.dx, -d.dy) * 180 / math.pi;
}

/// [angle] turned to the shortest way round (−180…180].
double _wrap(double angle) {
  var a = angle % 360;
  if (a > 180) a -= 360;
  if (a <= -180) a += 360;
  return a;
}

Offset _onCircle(Offset centre, double radius, double degrees) {
  final r = degrees * math.pi / 180;
  return centre + Offset(math.sin(r), -math.cos(r)) * radius;
}

void _paintText(
  Canvas canvas,
  String text,
  TextStyle style,
  Offset centre, {
  double rotation = 0,
}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  canvas.save();
  canvas.translate(centre.dx, centre.dy);
  canvas.rotate(rotation);
  painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
  canvas.restore();
}

/// The knob of "in quanti" (the board's *Dividi*): eight notches round a knurled
/// face, a finger on the rim sets the notch it is at. Each notch is a click
/// ([Feel.detent], a little higher for the higher notches, as on a rotary
/// switch) and the pointer swings to it with a small overshoot, as a sprung
/// detent does; pushing past the first or the eighth is a knock ([Feel.stop]).
/// The count is also what a screen reader adjusts (up and down), so the knob is
/// never the only way in.
class NotchKnob extends StatefulWidget {
  const NotchKnob({
    super.key,
    required this.count,
    required this.onChanged,
    required this.unitOf,
    required this.semanticLabel,
  });

  /// The knob's centre in a box of [size].
  static Offset centreOf(Size size) => size.center(Offset.zero);

  final int count;
  final ValueChanged<int> onChanged;

  /// What [count] people are called, under the figure ("1 persona", "3 persone").
  final String Function(int count) unitOf;
  final String semanticLabel;

  @override
  State<NotchKnob> createState() => _NotchKnobState();
}

class _NotchKnobState extends State<NotchKnob> {
  /// The finger is on the unused quarter, against an end: one knock, not a
  /// knock at every move of the finger.
  bool _knocked = false;

  void _set(int people) {
    final next = people.clamp(1, splitMax);
    if (next == widget.count) return;
    Feel.detent.play(pitch: 0.94 + next * 0.02);
    widget.onChanged(next);
  }

  /// A finger down or dragging at [local]. On the unused quarter at the bottom
  /// a tap goes to the nearer end, but a finger already turning stays on the end
  /// it was at: sliding by the bottom must not wrap eight round to one.
  void _touch(Offset local, Size size, {required bool dragging}) {
    final centre = NotchKnob.centreOf(size);
    // Too near the middle, the angle means nothing.
    if ((local - centre).distance < size.shortestSide * 0.12) return;
    final angle = _clockwise(centre, local);
    final unused = angle.abs() > -splitAngle(1) + 1; // a degree of float slack
    final end = widget.count * 2 > splitMax + 1 ? splitMax : 1;
    if (dragging && unused) {
      if (!_knocked && widget.count == end) Feel.stop.play();
      _knocked = true;
    } else {
      _knocked = false;
    }
    _set(dragging && unused ? end : splitCountAt(angle));
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final count = widget.count;
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        return Semantics(
          slider: true,
          label: widget.semanticLabel,
          value: '$count ${widget.unitOf(count)}',
          increasedValue:
              '${math.min(count + 1, splitMax)} ${widget.unitOf(math.min(count + 1, splitMax))}',
          decreasedValue:
              '${math.max(count - 1, 1)} ${widget.unitOf(math.max(count - 1, 1))}',
          onIncrease: () => _set(count + 1),
          onDecrease: () => _set(count - 1),
          excludeSemantics: true,
          // Raw pointer events, not a pan: a pan waits for the finger to travel
          // before it starts, and a dial answers from the first touch.
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (e) =>
                _touch(e.localPosition, size, dragging: false),
            onPointerMove: (e) => _touch(e.localPosition, size, dragging: true),
            onPointerUp: (_) => _knocked = false,
            onPointerCancel: (_) => _knocked = false,
            // The whole box, however loose its parent: the rim is the finger's.
            child: SizedBox.fromSize(
              size: size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    // The pointer is a thing with weight: it overshoots its
                    // notch a little and comes back.
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: splitAngle(count)),
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutBack,
                      builder: (context, pointer, _) =>
                          CustomPaint(painter: _KnobPainter(t, count, pointer)),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$count',
                        style: StrumentoText.figureSheet.copyWith(
                          fontSize: 40,
                          color: t.ink,
                        ),
                      ),
                      Text(
                        widget.unitOf(count),
                        style: StrumentoText.label.copyWith(color: t.soft),
                      ),
                    ],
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

class _KnobPainter extends CustomPainter {
  _KnobPainter(this.t, this.count, this.pointer);

  final StrumentoTokens t;
  final int count;

  /// Where the pointer is, in degrees: on its notch at rest, swinging to it
  /// while the knob turns.
  final double pointer;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final s = size.shortestSide;
    final face = s * 0.33;

    // The face, with its knurled edge.
    canvas.drawCircle(c, face, Paint()..color = t.screen);
    final knurl = Paint()
      ..color = t.soft.withValues(alpha: 0.55)
      ..strokeWidth = 1;
    for (var i = 0; i < 72; i++) {
      canvas.drawLine(
        _onCircle(c, face - 5, i * 5),
        _onCircle(c, face, i * 5),
        knurl,
      );
    }

    // The eight notches, each with its number.
    for (var n = 1; n <= splitMax; n++) {
      final chosen = n == count;
      final angle = splitAngle(n);
      canvas.drawLine(
        _onCircle(c, face + 5, angle),
        _onCircle(c, face + 10, angle),
        Paint()
          ..color = chosen ? t.ink : t.soft.withValues(alpha: 0.6)
          ..strokeWidth = chosen ? 2 : 1,
      );
      _paintText(
        canvas,
        '$n',
        StrumentoText.label.copyWith(
          fontSize: chosen ? 15 : 13,
          fontWeight: chosen ? FontWeight.w700 : FontWeight.w400,
          color: chosen ? t.ink : t.soft,
        ),
        _onCircle(c, s * 0.455, angle),
      );
    }

    // The lamp-coloured tick on the face, pointing at the chosen notch.
    canvas.drawLine(
      _onCircle(c, face * 0.62, pointer),
      _onCircle(c, face * 0.88, pointer),
      Paint()
        ..color = t.lamp
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_KnobPainter old) =>
      old.count != count || old.pointer != pointer || old.t != t;
}

/// The jog wheel of the date (the board's *Data*): a wheel with no end of travel,
/// as on a video editor. Turning it with a finger moves the day a notch at a
/// time, and a week at a time once the finger is quick ([wheelDays]). The days
/// scroll under the orange index at the top; the ones after [last] (today) are
/// dimmed, and the wheel stops at them. Up and down are what a screen reader
/// adjusts, so the wheel is never the only way in.
class JogWheel extends StatefulWidget {
  const JogWheel({
    super.key,
    required this.date,
    required this.first,
    required this.last,
    required this.onChanged,
    required this.labelOf,
    required this.title,
    required this.subtitle,
    required this.semanticLabel,
  });

  /// The wheel's centre in a box of [size]: below the middle, the arc of days
  /// has the room above it.
  static Offset centreOf(Size size) =>
      Offset(size.width / 2, size.height * 0.573);

  final DateTime date;
  final DateTime first;
  final DateTime last;
  final ValueChanged<DateTime> onChanged;

  /// What a day is called on the arc ("gio 10", "oggi").
  final String Function(DateTime day) labelOf;

  /// What the face says of the chosen day, big ("Ieri") and small ("13 dicembre").
  final String title;
  final String subtitle;
  final String semanticLabel;

  @override
  State<JogWheel> createState() => _JogWheelState();
}

class _JogWheelState extends State<JogWheel> {
  /// The finger's travel not yet turned into a day, in degrees (±6 at most).
  double _rest = 0;
  double _speed = 0;

  /// Where the finger was last, round the wheel; null while it is down on the
  /// middle of the face, where the angle means nothing.
  double? _angle;
  Duration? _lastTime;

  /// The wheel is at the end of its road and has already said so: one knock for
  /// a push, not one for every few degrees of it.
  bool _atEnd = false;

  /// The day as the last event left it: the parent only rebuilds on the next
  /// frame, and two events inside one frame must not both start from the old day.
  DateTime? _day;

  @override
  void didUpdateWidget(JogWheel old) {
    super.didUpdateWidget(old);
    _day = null; // the parent has spoken
  }

  /// Too near the middle, the angle swings wildly: the face is not the rim.
  bool _onFace(Offset local, Size size) =>
      (local - JogWheel.centreOf(size)).distance < size.shortestSide * 0.12;

  void _start(Offset local, Size size, Duration? time) {
    _angle = _onFace(local, size)
        ? null
        : _clockwise(JogWheel.centreOf(size), local);
    _lastTime = time;
    _speed = 0;
  }

  void _move(Offset local, Size size, Duration? time) {
    if (_onFace(local, size)) {
      _angle = null;
      return;
    }
    final now = _clockwise(JogWheel.centreOf(size), local);
    final previous = _angle;
    final before = _lastTime;
    _angle = now;
    _lastTime = time;
    if (previous == null) return; // just left the face: start from here
    final delta = _wrap(now - previous);
    final seconds = (before != null && time != null)
        ? (time - before).inMicroseconds / 1e6
        : 0.0;
    // Smoothed: one event is too noisy to tell a quick finger from a slow one.
    final instant = seconds > 0 ? delta.abs() / seconds : 0.0;
    _speed = _speed * 0.5 + instant * 0.5;

    var day = _day ?? widget.date;
    var rest = _rest + delta;
    while (rest.abs() >= wheelDegreesPerDay) {
      final sign = rest.sign.toInt();
      // Clockwise is back in time, as the labels run past the index.
      final next = shiftDay(
        day,
        -sign * wheelDays(_speed),
        widget.first,
        widget.last,
      );
      rest -= sign * wheelDegreesPerDay;
      if (next == day) {
        rest = 0; // the end of the road: nothing more to turn
        if (!_atEnd) Feel.stop.play();
        _atEnd = true;
        break;
      }
      _atEnd = false;
      day = next;
    }
    setState(() => _rest = rest);
    if (day != (_day ?? widget.date)) {
      _day = day;
      // a day is a click, a week (a quick finger) a heavier one
      (wheelDays(_speed) > 1 ? Feel.land : Feel.detent).play();
      widget.onChanged(day);
    }
  }

  void _end() => setState(() {
    _rest = 0;
    _angle = null;
    _atEnd = false;
  });

  void _step(int days) {
    final next = shiftDay(widget.date, days, widget.first, widget.last);
    if (next == widget.date) return;
    Feel.detent.play();
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        final centre = JogWheel.centreOf(size);
        return Semantics(
          slider: true,
          label: widget.semanticLabel,
          value: widget.title,
          increasedValue: widget.labelOf(
            shiftDay(widget.date, 1, widget.first, widget.last),
          ),
          decreasedValue: widget.labelOf(
            shiftDay(widget.date, -1, widget.first, widget.last),
          ),
          onIncrease: () => _step(1),
          onDecrease: () => _step(-1),
          excludeSemantics: true,
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (e) => _start(e.localPosition, size, e.timeStamp),
            onPointerMove: (e) => _move(e.localPosition, size, e.timeStamp),
            onPointerUp: (_) => _end(),
            onPointerCancel: (_) => _end(),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _WheelPainter(
                      t: t,
                      date: widget.date,
                      first: widget.first,
                      last: widget.last,
                      rest: _rest,
                      labelOf: widget.labelOf,
                    ),
                  ),
                ),
                Positioned(
                  left: centre.dx - 70,
                  width: 140,
                  top: centre.dy - 30,
                  child: Column(
                    children: [
                      Text(
                        widget.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: StrumentoText.figureSheet.copyWith(
                          fontSize: 28,
                          color: t.ink,
                        ),
                      ),
                      Text(
                        widget.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: StrumentoText.label.copyWith(color: t.soft),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _WheelPainter extends CustomPainter {
  _WheelPainter({
    required this.t,
    required this.date,
    required this.first,
    required this.last,
    required this.rest,
    required this.labelOf,
  });

  /// Days are spaced on the arc this far apart, and each one is a notch of
  /// [wheelDegreesPerDay] on the face.
  static const _labelStep = 24.5;

  final StrumentoTokens t;
  final DateTime date;
  final DateTime first;
  final DateTime last;
  final double rest;
  final String Function(DateTime) labelOf;

  @override
  void paint(Canvas canvas, Size size) {
    final c = JogWheel.centreOf(size);
    final face = math.min(size.width * 0.22, 82.0);
    final ymd = DateUtils.dateOnly;

    // The face and its ring of day ticks, which turns with the finger.
    canvas.drawCircle(c, face, Paint()..color = t.screen);
    final utcDay =
        DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    final turn = -utcDay * wheelDegreesPerDay + rest;
    final tick = Paint()
      ..color = t.soft.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    for (var i = 0; i < 60; i++) {
      final a = turn + i * wheelDegreesPerDay;
      canvas.drawLine(_onCircle(c, face - 6, a), _onCircle(c, face, a), tick);
    }
    canvas.drawCircle(
      _onCircle(c, face * 0.5, turn - 54),
      4,
      Paint()..color = t.lamp,
    );

    // The days on the arc, sliding under the index with the finger.
    final slide = rest / wheelDegreesPerDay * _labelStep;
    for (var i = -3; i <= 3; i++) {
      final day = DateTime(date.year, date.month, date.day + i);
      if (ymd(day).isBefore(ymd(first))) continue;
      final angle = i * _labelStep + slide;
      final chosen = i == 0;
      final future = ymd(day).isAfter(ymd(last));
      _paintText(
        canvas,
        labelOf(day),
        StrumentoText.label.copyWith(
          fontSize: chosen ? 15 : 13,
          fontWeight: chosen ? FontWeight.w700 : FontWeight.w400,
          color: chosen ? t.ink : t.soft.withValues(alpha: future ? 0.4 : 1),
        ),
        _onCircle(c, face + 32, angle),
        rotation: angle * math.pi / 180,
      );
    }

    // The index: an orange point at the top, over the chosen day.
    final tip = Offset(c.dx, c.dy - face - 9);
    canvas.drawPath(
      Path()
        ..moveTo(tip.dx - 5, tip.dy - 8)
        ..lineTo(tip.dx + 5, tip.dy - 8)
        ..lineTo(tip.dx, tip.dy)
        ..close(),
      Paint()..color = t.lamp,
    );
  }

  @override
  bool shouldRepaint(_WheelPainter old) =>
      old.date != date || old.rest != rest || old.t != t || old.last != last;
}

/// The marks on the date tile: six short ticks and the index.
class TickGlyph extends StatelessWidget {
  const TickGlyph({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(40, 16),
    painter: _TickGlyphPainter(StrumentoTokens.of(context)),
  );
}

class _TickGlyphPainter extends CustomPainter {
  _TickGlyphPainter(this.t);
  final StrumentoTokens t;

  @override
  void paint(Canvas canvas, Size size) {
    final soft = Paint()
      ..color = t.soft
      ..strokeWidth = 1;
    for (var i = 0; i < 6; i++) {
      final x = 1.0 + i * 5.5;
      canvas.drawLine(
        Offset(x, size.height - 9),
        Offset(x, size.height - 1),
        soft,
      );
    }
    canvas.drawLine(
      Offset(size.width - 1, 0),
      Offset(size.width - 1, size.height - 1),
      Paint()
        ..color = t.ink
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_TickGlyphPainter old) => old.t != t;
}

/// The small knob on the *Dividi* tile: a face with the lamp's dot at the notch
/// [count] points at, and eight little rays round it.
class KnobGlyph extends StatelessWidget {
  const KnobGlyph({super.key, required this.count, this.lit = false});

  final int count;

  /// The split is on: the face turns dark.
  final bool lit;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(34, 34),
    painter: _KnobGlyphPainter(StrumentoTokens.of(context), count, lit),
  );
}

class _KnobGlyphPainter extends CustomPainter {
  _KnobGlyphPainter(this.t, this.count, this.lit);
  final StrumentoTokens t;
  final int count;
  final bool lit;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    for (var n = 1; n <= splitMax; n++) {
      canvas.drawLine(
        _onCircle(c, 14, splitAngle(n)),
        _onCircle(c, 16.5, splitAngle(n)),
        Paint()
          ..color = t.soft.withValues(alpha: 0.7)
          ..strokeWidth = 1,
      );
    }
    canvas.drawCircle(c, 11.5, Paint()..color = lit ? t.keyFace : t.screen);
    canvas.drawCircle(
      _onCircle(c, 7, splitAngle(count)),
      2.2,
      Paint()..color = t.lamp,
    );
  }

  @override
  bool shouldRepaint(_KnobGlyphPainter old) =>
      old.count != count || old.lit != lit || old.t != t;
}
