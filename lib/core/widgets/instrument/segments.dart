import 'dart:math' as math;

import 'package:budgetti/core/feel.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:flutter/material.dart';

/// The slider: a groove with two or three words and a thumb on the chosen one,
/// the inverse face (the dark key in light, the light one in dark). Equal parts,
/// one line each: the words never break, so they are short.
///
/// The thumb is a thing to hold: a finger on it carries it along the groove and
/// every edge it crosses is a click ([Feel.detent]) that already chooses, a tap
/// sends it across, and let go it settles on a word. Past the ends of the groove
/// it stops ([Feel.stop]). Each word takes the thumb's colour exactly where the
/// thumb is under it.
class InstrumentSegments<T extends Object> extends StatefulWidget {
  const InstrumentSegments({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.onSheet = false,
  });

  /// The thumb, and a segment's touch area, so tests can read them.
  static const thumbKey = ValueKey('segment-thumb');
  static Key hitKey(Object value) => ValueKey('segment-hit-$value');

  static const double _groove = 36;
  static const double _pill = 30;
  static const double _touch = 48;
  static const double _margin = 3;

  final List<({T value, String label})> options;
  final T value;
  final ValueChanged<T> onChanged;

  /// The groove is on the white sheet, not on the grey body: the step the
  /// sheet's fields take (on the dark sheet `tile` would vanish into it).
  final bool onSheet;

  @override
  State<InstrumentSegments<T>> createState() => _InstrumentSegmentsState<T>();
}

class _InstrumentSegmentsState<T extends Object>
    extends State<InstrumentSegments<T>>
    with SingleTickerProviderStateMixin {
  /// Where the thumb is, in segments: 0 the first, 1 the second, any between
  /// while it travels.
  late final AnimationController _at;

  bool _dragging = false;
  bool _pastEnd = false;

  /// The segment the thumb last chose; what a drag reports changes of.
  int _chosen = 0;

  int _indexOf(T value) =>
      math.max(0, widget.options.indexWhere((o) => o.value == value));

  @override
  void initState() {
    super.initState();
    _chosen = _indexOf(widget.value);
    _at = AnimationController.unbounded(vsync: this, value: _chosen.toDouble());
  }

  @override
  void didUpdateWidget(InstrumentSegments<T> old) {
    super.didUpdateWidget(old);
    if (!_dragging) _settle();
  }

  @override
  void dispose() {
    _at.dispose();
    super.dispose();
  }

  /// The thumb goes to the word the owner's value names.
  void _settle() {
    final target = _indexOf(widget.value);
    _chosen = target;
    if (_at.value == target) return;
    _at.animateTo(
      target.toDouble(),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
    );
  }

  void _tap(T value) {
    if (value != widget.value) Feel.detent.play();
    widget.onChanged(value);
  }

  void _follow(double x, double width) {
    final n = widget.options.length;
    // The thumb's centre is under the finger, between the first word's centre
    // and the last one's.
    final raw = x / (width / n) - 0.5;
    final pos = raw.clamp(0.0, n - 1.0);
    _at.value = pos;
    final past = raw < -0.5 || raw > n - 0.5;
    if (past && !_pastEnd) Feel.stop.play();
    _pastEnd = past;
    final near = pos.round();
    if (near != _chosen) {
      _chosen = near;
      Feel.detent.play();
      widget.onChanged(widget.options[near].value);
    }
  }

  void _release() {
    _dragging = false;
    _pastEnd = false;
    _at.animateTo(
      _chosen.toDouble(),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
    );
    Feel.land.play();
    // If the owner kept another value, the thumb goes back to it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_dragging) _settle();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final n = widget.options.length;
    return SizedBox(
      height: InstrumentSegments._touch,
      child: LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (d) {
              _dragging = true;
              _follow(d.localPosition.dx, width);
            },
            onHorizontalDragUpdate: (d) => _follow(d.localPosition.dx, width),
            onHorizontalDragEnd: (_) => _release(),
            // a tap that won the arena is cancelled too: only a drag lets go
            onHorizontalDragCancel: () {
              if (_dragging) _release();
            },
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: InstrumentSegments._groove,
                  width: double.infinity,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: widget.onSheet ? t.sheetTile : t.tile,
                      borderRadius: BorderRadius.circular(
                        InstrumentSegments._groove / 2,
                      ),
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: _at,
                  builder: (context, _) => Positioned(
                    left: _at.value * width / n + InstrumentSegments._margin,
                    width: width / n - 2 * InstrumentSegments._margin,
                    top:
                        (InstrumentSegments._touch - InstrumentSegments._pill) /
                        2,
                    height: InstrumentSegments._pill,
                    child: DecoratedBox(
                      key: InstrumentSegments.thumbKey,
                      decoration: BoxDecoration(
                        color: t.inverseFace,
                        borderRadius: BorderRadius.circular(
                          InstrumentSegments._pill / 2,
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (var i = 0; i < n; i++)
                      Expanded(child: _segment(i, t, width)),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _segment(int i, StrumentoTokens t, double width) {
    final o = widget.options[i];
    final chosen = o.value == widget.value;
    return Semantics(
      button: true,
      selected: chosen,
      label: o.label,
      onTap: () => _tap(o.value),
      excludeSemantics: true,
      child: GestureDetector(
        key: InstrumentSegments.hitKey(o.value),
        behavior: HitTestBehavior.opaque,
        onTap: () => _tap(o.value),
        child: SizedBox(
          height: InstrumentSegments._touch,
          child: AnimatedBuilder(
            animation: _at,
            builder: (context, _) {
              final moving = _at.value != _at.value.roundToDouble();
              final under = (_at.value - i).abs() < 0.5;
              final word = Center(
                child: Padding(
                  // the room the word had inside the thumb
                  padding: const EdgeInsets.symmetric(
                    horizontal: InstrumentSegments._margin,
                  ),
                  child: Text(
                    o.label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: StrumentoText.detail.copyWith(
                      fontWeight: under ? FontWeight.w600 : FontWeight.w500,
                      color: under ? t.inverseText : t.soft,
                    ),
                  ),
                ),
              );
              if (!moving) return word;
              // The thumb is between words: each takes the thumb's colour exactly
              // where the thumb is under it, and its own where it is not.
              final segment = width / widget.options.length;
              final left =
                  _at.value * segment +
                  InstrumentSegments._margin -
                  i * segment;
              final from = (left / segment).clamp(0.0, 1.0);
              final to =
                  ((left + segment - 2 * InstrumentSegments._margin) / segment)
                      .clamp(0.0, 1.0);
              return ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (bounds) => LinearGradient(
                  colors: [
                    t.soft,
                    t.soft,
                    t.inverseText,
                    t.inverseText,
                    t.soft,
                    t.soft,
                  ],
                  stops: [0, from, from, to, to, 1],
                ).createShader(bounds),
                child: word,
              );
            },
          ),
        ),
      ),
    );
  }
}
