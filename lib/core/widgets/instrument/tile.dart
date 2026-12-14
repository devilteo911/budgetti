import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:flutter/material.dart';

/// A tile: the field of a module. It is touched and opens its panel. [chosen] is
/// the one that is open (outlined in ink); no [onTap] is a tile that is not
/// available (faded); [error] says in the lamp colour what to correct, where the
/// value would be.
class InstrumentTile extends StatelessWidget {
  const InstrumentTile({
    super.key,
    required this.label,
    required this.value,
    this.onTap,
    this.chosen = false,
    this.error,
  });

  /// What the tile is called in tests.
  static const faceKey = Key('tile-face');

  final String label;
  final String value;
  final VoidCallback? onTap;
  final bool chosen;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final border = error != null
        ? Border.all(color: t.lamp, width: 1.5)
        : chosen
            ? Border.all(color: t.ink, width: 2)
            : null;

    return Semantics(
      button: onTap != null,
      enabled: onTap != null,
      label: '$label, ${error ?? value}',
      onTap: onTap,
      excludeSemantics: true,
      child: Opacity(
        opacity: onTap == null ? 0.45 : 1,
        child: Pressable(
          onPressed: onTap,
          builder: (context, pressed) => AnimatedScale(
            scale: pressed ? 0.98 : 1,
            duration: const Duration(milliseconds: 120),
            child: DecoratedBox(
              key: faceKey,
              decoration: BoxDecoration(color: t.tile, borderRadius: BorderRadius.circular(22), border: border),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(label, style: StrumentoText.label.copyWith(color: t.soft)),
                    const SizedBox(height: 8),
                    Text(
                      error ?? value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: error != null
                          ? StrumentoText.detail.copyWith(color: t.lampText)
                          : StrumentoText.value.copyWith(color: t.ink),
                    ),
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
