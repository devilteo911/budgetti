import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:flutter/material.dart';

enum BarButtonTone {
  /// Amber: the one thing the screen adds or saves.
  action,

  /// Grey: the alternative to it, readable at rest.
  secondary,

  /// Dark with a lamp: what cannot be undone.
  irreversible,

  /// Dark, no lamp: the main of two quiet choices ("Apri il piano").
  dark,
}

/// A bar button: a capsule with a word. No [onPressed] is a button that is not
/// available (faded); [busy] is one that has begun (ticks instead of the word).
class BarButton extends StatelessWidget {
  const BarButton({
    super.key,
    required this.label,
    this.onPressed,
    this.tone = BarButtonTone.action,
    this.busy = false,
    this.wide = false,
    this.onSheet = false,
  });

  /// What the face of the button is called in tests.
  static const faceKey = Key('bar-button-face');

  /// The amber key's lower edge, and the room kept under every tone so a row of
  /// them lines up.
  static const double _edge = 3;
  static const double _height = 46;

  /// A [wide] one stands taller: 56 in all, the amber one being a 53 face over
  /// its 3 px edge.
  static const double _wideHeight = 56;

  final String label;
  final VoidCallback? onPressed;
  final BarButtonTone tone;
  final bool busy;

  /// Full width and taller: the button that closes a sheet or answers a question.
  final bool wide;

  /// The button is on the white sheet, not on the grey body: the secondary one
  /// takes the step the sheet's fields take.
  final bool onSheet;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final (face, ink) = switch (tone) {
      BarButtonTone.action => (t.amber, t.onAmber),
      BarButtonTone.secondary => (onSheet ? t.sheetTile : t.tile, t.ink),
      BarButtonTone.irreversible || BarButtonTone.dark => (t.keyFace, t.onKey),
    };
    final active = onPressed != null && !busy;
    final amber = tone == BarButtonTone.action;
    final height = wide ? _wideHeight - (amber ? _edge : 0) : _height;
    final edgeRoom = wide && !amber ? 0.0 : _edge;
    final text = StrumentoText.value.copyWith(
      fontWeight: FontWeight.w600,
      color: ink,
    );

    return Semantics(
      button: true,
      enabled: active,
      label: label,
      onTap: active ? onPressed : null,
      excludeSemantics: true,
      child: Opacity(
        opacity: onPressed == null && !busy ? 0.4 : 1,
        child: Pressable(
          onPressed: active ? onPressed : null,
          pressedScale: 0.95,
          builder: (context, pressed) => ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 124, minHeight: 48),
            child: Padding(
              padding: EdgeInsets.only(bottom: edgeRoom),
              child: DecoratedBox(
                key: faceKey,
                decoration: BoxDecoration(
                  color: face,
                  borderRadius: BorderRadius.circular(height / 2),
                  boxShadow: tone == BarButtonTone.action && !pressed
                      ? [
                          BoxShadow(
                            color: t.amberEdge,
                            offset: const Offset(0, _edge),
                          ),
                        ]
                      : null,
                ),
                child: SizedBox(
                  height: height,
                  width: wide ? double.infinity : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: busy
                          ? [_Ticks(color: ink)]
                          : [
                              if (tone == BarButtonTone.irreversible) ...[
                                const Lamp(on: true),
                                const SizedBox(width: 8),
                              ],
                              // A label that does not fit gets smaller, not cut.
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(label, maxLines: 1, style: text),
                                ),
                              ),
                            ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Five bars rising and falling: the work has begun.
class _Ticks extends StatefulWidget {
  const _Ticks({required this.color});

  final Color color;

  @override
  State<_Ticks> createState() => _TicksState();
}

class _TicksState extends State<_Ticks> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, _) => Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (var i = 0; i < 5; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Container(
            width: 2,
            height: 8 + 12 * (0.5 + 0.5 * _wave(_c.value + i / 5)),
            color: widget.color,
          ),
        ],
      ],
    ),
  );

  double _wave(double phase) => (1 - (phase % 1 * 2 - 1).abs());
}
