import 'dart:math' show max;

import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:flutter/material.dart';

/// A tile: the field of a module. It is touched and opens its panel. [chosen] is
/// the one that is open (outlined in ink); no [onPressed] is a tile that is not
/// available (faded); [error] says in the lamp colour what to correct, where the
/// value would be. A [height] fixes the tile (the label at the top, the value at
/// the foot) so a row of them is level, at the board's text size (a larger font
/// grows it, or the value would be cut off); [leading] stands where the label would,
/// which stays what a screen reader says; an [adornment] stands at the top right
/// (the marks of a dial, a link): decoration, never read aloud. A [caption] is a
/// second line under the value ("ministeriale"); a [placeholder] value is what an
/// empty tile says ("Facoltativo"), in the soft colour; [flagged] outlines the
/// tile in the lamp colour while a message stands elsewhere (a value too long for
/// a tile says what to correct under the row, not in it). A [valueStyle] sets the
/// value larger than the module's 16 (the profile's ATECO code and rates), and an
/// [inset] narrower than 16 gives a row of three tiles the room for their labels.
/// An [inert] tile says a fact that is not the owner's to change (the kind of a
/// calendar deadline): not a button, and not faded like one that is unavailable.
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
    this.caption,
    this.placeholder = false,
    this.flagged = false,
    this.onSheet = false,
    this.valueStyle,
    this.inset = 16,
    this.inert = false,
    this.trailing,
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
  final String? caption;
  final bool placeholder;
  final bool flagged;
  final TextStyle? valueStyle;
  final double inset;
  final bool inert;

  /// A mark at the right, centred on the tile (the chevron of a tile that opens a
  /// choice); it does not take the touch.
  final Widget? trailing;

  /// Laid on the white sheet, not on the body: one step in from the sheet.
  final bool onSheet;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final border = error != null || flagged
        ? Border.all(color: t.lamp, width: 1.5)
        : chosen
        ? Border.all(color: t.ink, width: 2)
        : null;

    return Semantics(
      button: onPressed != null,
      enabled: onPressed != null,
      label: '$label, ${error ?? value}${caption == null ? '' : ', $caption'}',
      onTap: onPressed,
      excludeSemantics: true,
      child: Opacity(
        opacity: onPressed == null && !inert ? 0.45 : 1,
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
              // the board's height at its text size; a larger font grows it, or the
              // value would be cut off
              // ponytail: scale(1) is the linear factor; a non-linear font scaler
              // grows the 16-21 px text less than that, so the tile errs tall
              height: height == null
                  ? null
                  : height! * max(1, MediaQuery.textScalerOf(context).scale(1)),
              child: Stack(
                fit: height == null ? StackFit.loose : StackFit.expand,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      inset,
                      12,
                      inset,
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
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              error ?? value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: error != null
                                  ? StrumentoText.detail.copyWith(
                                      color: t.lampText,
                                    )
                                  : (valueStyle ?? StrumentoText.value)
                                        .copyWith(
                                          color: placeholder ? t.soft : t.ink,
                                        ),
                            ),
                            if (caption != null)
                              Text(
                                caption!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: StrumentoText.label.copyWith(
                                  color: t.soft,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (trailing != null)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: EdgeInsets.only(right: inset),
                            child: trailing,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
