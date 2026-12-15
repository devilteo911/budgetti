import 'dart:math' as math;

import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:flutter/material.dart';

enum RoundKeyTone {
  /// Dark with a light icon: the controls.
  dark,

  /// On the tile: back, close.
  light,

  /// The one key that adds or saves.
  amber,
}

/// A round key. 44 in a screen's controls, 36 in a bar's, 48 for the add key; the
/// touch area is always at least 48. [lamp] lights the dot at its corner; no
/// [onPressed] is a key that is off. [onSheet] is a light key laid on the white
/// sheet, not on the body: one step in from the sheet, as the sheet's tiles.
class RoundKey extends StatelessWidget {
  const RoundKey({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
    this.lamp = false,
    this.size = 44,
    this.tone = RoundKeyTone.dark,
    this.onSheet = false,
  });

  /// What the face of the key is called in tests.
  static const faceKey = Key('round-key-face');

  final IconData icon;

  /// What a screen reader says: a key has no text.
  final String label;
  final VoidCallback? onPressed;
  final bool lamp;
  final double size;
  final RoundKeyTone tone;
  final bool onSheet;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final area = math.max(48.0, size);
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Opacity(
        opacity: onPressed == null ? 0.4 : 1,
        child: Pressable(
          onPressed: onPressed,
          pressedScale: 0.92,
          builder: (context, pressed) => SizedBox.square(
            dimension: area,
            child: Center(
              child: SizedBox.square(
                key: faceKey,
                dimension: size,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: switch (tone) {
                          RoundKeyTone.dark => BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              center: const Alignment(-0.4, -0.5),
                              radius: 1,
                              colors: [
                                Color.lerp(t.keyFace, t.onKey, 0.1)!,
                                t.keyFace,
                              ],
                            ),
                          ),
                          RoundKeyTone.light => BoxDecoration(
                            shape: BoxShape.circle,
                            color: onSheet ? t.sheetTile : t.tile,
                          ),
                          RoundKeyTone.amber => BoxDecoration(
                            shape: BoxShape.circle,
                            color: t.amber,
                            boxShadow: [
                              BoxShadow(
                                color: t.amberEdge,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                        },
                        child: Icon(
                          icon,
                          size: size * 0.45,
                          color: switch (tone) {
                            RoundKeyTone.dark => t.onKey,
                            RoundKeyTone.light => t.ink,
                            RoundKeyTone.amber => t.onAmber,
                          },
                        ),
                      ),
                    ),
                    if (lamp)
                      const Positioned(top: 0, right: 0, child: Lamp(on: true)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
