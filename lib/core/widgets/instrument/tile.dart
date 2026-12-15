import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:flutter/material.dart';

/// A tile: the field of a module. It is touched and opens its panel. [chosen] is
/// the one that is open (outlined in ink); no [onPressed] is a tile that is not
/// available (faded); [error] says in the lamp colour what to correct, where the
/// value would be. A [height] fixes the tile (the label at the top, the value at
/// the foot) so a row of them is level; [leading] stands where the label would,
/// which stays what a screen reader says; an [adornment] stands at the top right
/// (the marks of a dial, a link): decoration, never read aloud.
class InstrumentTile extends StatelessWidget {
  const InstrumentTile({
    super.key,
    required this.label,
    required this.value,
    this.onPressed,
    this.chosen = false,
    this.error,
    this.height,
    this.leading,
    this.adornment,
    this.onSheet = false,
  });

  /// What the tile is called in tests.
  static const faceKey = Key('tile-face');

  final String label;
  final String value;
  final VoidCallback? onPressed;
  final bool chosen;
  final String? error;
  final double? height;
  final Widget? leading;
  final Widget? adornment;

  /// Laid on the white sheet, not on the body: one step in from the sheet.
  final bool onSheet;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final border = error != null
        ? Border.all(color: t.lamp, width: 1.5)
        : chosen
        ? Border.all(color: t.ink, width: 2)
        : null;

    return Semantics(
      button: onPressed != null,
      enabled: onPressed != null,
      label: '$label, ${error ?? value}',
      onTap: onPressed,
      excludeSemantics: true,
      child: Opacity(
        opacity: onPressed == null ? 0.45 : 1,
        child: Pressable(
          onPressed: onPressed,
          pressedScale: 0.98,
          builder: (context, pressed) => DecoratedBox(
            key: faceKey,
            decoration: BoxDecoration(
              color: onSheet ? t.sheetTile : t.tile,
              borderRadius: BorderRadius.circular(22),
              border: border,
            ),
            child: SizedBox(
              height: height,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  height == null ? 14 : 11,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: height == null
                      ? MainAxisAlignment.start
                      : MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        leading ??
                            Flexible(
                              child: Text(
                                label,
                                // "Categoria, suggerita" wraps beside the disc
                                // rather than being cut.
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: StrumentoText.label.copyWith(
                                  color: t.soft,
                                ),
                              ),
                            ),
                        if (adornment != null) ...[
                          const SizedBox(width: 6),
                          adornment!,
                        ],
                      ],
                    ),
                    if (height == null) const SizedBox(height: 8),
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
