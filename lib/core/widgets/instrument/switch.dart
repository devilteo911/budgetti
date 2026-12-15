import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:flutter/material.dart';

/// The switch of the boards: a 52 by 30 groove, amber when it is on and the
/// theme's switch-off grey when it is off, with a dark knob that slides to the
/// side it answers. With no [onChanged] it is a picture of a state (the tile
/// that holds it is what is touched).
class InstrumentSwitch extends StatelessWidget {
  const InstrumentSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label = '',
  });

  /// What the groove is called in tests.
  static const faceKey = Key('switch-face');
  static const knobKey = Key('switch-knob');

  static const double _width = 52;
  static const double _height = 30;
  static const double _knob = 22;

  final bool value;
  final ValueChanged<bool>? onChanged;

  /// What a screen reader says the switch is.
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final face = SizedBox(
      width: _width,
      height: _height,
      child: AnimatedContainer(
        key: faceKey,
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: value ? t.amber : t.track,
          borderRadius: BorderRadius.circular(_height / 2),
        ),
        padding: const EdgeInsets.all((_height - _knob) / 2),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: DecoratedBox(
          key: knobKey,
          // darker than the groove in both themes (the dark theme's key face is the
          // same grey as its groove, which would lose the knob)
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color.lerp(t.onAmber, t.keyFace, 0.5),
          ),
          child: const SizedBox.square(dimension: _knob),
        ),
      ),
    );
    final change = onChanged;
    if (change == null) return face;
    return Semantics(
      toggled: value,
      label: label,
      onTap: () => change(!value),
      excludeSemantics: true,
      child: Pressable(
        onPressed: () => change(!value),
        pressedScale: 0.96,
        // a touch target of 48, the groove being 30 tall
        builder: (context, pressed) =>
            SizedBox(height: 48, child: Center(child: face)),
      ),
    );
  }
}
