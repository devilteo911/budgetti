import 'package:budgetti/core/theme/strumento.dart';
import 'package:flutter/material.dart';

/// The orange lamp: lit only when something needs a decision. Out, it is a pale
/// dot that says "this place has a lamp, nothing to see". Decoration only: the
/// widget that carries it says in words what it means.
class Lamp extends StatelessWidget {
  static const double _size = 8;

  const Lamp({super.key, required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: on ? t.lamp : t.soft.withValues(alpha: 0.3),
          boxShadow: on
              ? [BoxShadow(color: t.lamp.withValues(alpha: 0.5), blurRadius: 4)]
              : null,
        ),
        child: SizedBox.square(dimension: _size),
      ),
    );
  }
}
