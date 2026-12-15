import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:flutter/material.dart';

/// Pieces the add screen and the transaction's page share: the display with its
/// amber caret, the description field that looks like a tile's value, and the
/// discs on the tiles.

/// The display of the board: the day, the amount big with the amber caret, the
/// currency at its foot, a hairline and what the screen has to say (a refusal, or
/// what the ledger knows). 200 high whatever the caption: the caption is anchored
/// at the foot and the amount stands above it. No [figure] is dashes, never a zero.
/// ponytail: the numbers are measured on `Aggiungi3.png`. The shared
/// `InstrumentDisplay` takes the same 72 figure through `figureStyle` (the page of a
/// transaction does), but this one is 200 high with a hairline and a caption anchored
/// at its foot. Fold the two when a third screen wants this one's, not before.
class AddDisplay extends StatelessWidget {
  const AddDisplay({
    super.key,
    required this.label,
    required this.figure,
    required this.unit,
    required this.noFigure,
    required this.caption,
    this.lamp = true,
  });

  final String label;
  final String? figure;
  final String unit;

  /// What stands for no amount yet, with the separator of the language.
  final String noFigure;
  final ({String text, bool error})? caption;

  /// The add screen's display is lit while it edits; a page that only shows is not.
  final bool lamp;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final soft = StrumentoText.label.copyWith(color: t.soft);
    final style = StrumentoText.figureHero.copyWith(
      color: figure == null ? t.soft.withValues(alpha: 0.35) : t.ink,
    );
    final c = caption;
    return MergeSemantics(
      child: SizedBox(
        height: 200,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: t.screen,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(label, style: soft)),
                    if (lamp) const Lamp(on: true),
                  ],
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 2, bottom: 9),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // A long amount shrinks to the room it has.
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    figure ?? noFigure,
                                    maxLines: 1,
                                    style: style,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 12),
                                    child: ColoredBox(
                                      color: t.amber,
                                      child: const SizedBox(
                                        width: 2,
                                        height: 52,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              unit,
                              style: StrumentoText.name.copyWith(
                                fontSize: 24,
                                color: t.soft,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                ColoredBox(
                  color: t.ink.withValues(alpha: 0.1),
                  child: const SizedBox(height: 1, width: double.infinity),
                ),
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 17),
                  child: Text(
                    c?.text ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: soft.copyWith(
                      color: c != null && c.error ? t.lampText : t.soft,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// An icon on a dark disc: a category's, an account's.
class IconDisc extends StatelessWidget {
  const IconDisc({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(shape: BoxShape.circle, color: t.keyFace),
      child: SizedBox.square(
        dimension: 32,
        child: Icon(icon, size: 16, color: t.onKey),
      ),
    );
  }
}

/// The description: a tile with its label and a field that looks like its value.
/// The keyboard it raises takes the keypad's place; Done puts the keypad back.
class DescriptionTile extends StatelessWidget {
  const DescriptionTile({
    super.key,
    required this.controller,
    required this.focus,
    required this.label,
    required this.height,
    this.error,
    this.hint,
    this.fieldKey,
    this.keyboardType,
    this.autofocus = false,
    this.onChanged,
    this.trailing,
    this.suffix,
    this.onSheet = false,
    this.capitalization = TextCapitalization.sentences,
    this.autocorrect = true,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final String label;
  final double height;

  /// An address, an id or a name that is not a sentence says `none` and turns
  /// autocorrect off.
  final TextCapitalization capitalization;
  final bool autocorrect;

  /// What to correct. An empty field says it where the value goes; one with
  /// something typed says it where the label is (the typed value stays).
  final String? error;

  /// What an empty field suggests ("Rata rottamazione, bollo…"), in the soft
  /// colour; a refusal takes its place.
  final String? hint;
  final Key? fieldKey;
  final TextInputType? keyboardType;
  final bool autofocus;
  final ValueChanged<String>? onChanged;

  /// A mark at the right, centred on the tile (a currency, the keys of a count).
  final Widget? trailing;

  /// Text that follows what is typed, on the same line (", da 95,80 €").
  final String? suffix;

  /// Laid on the white sheet, not on the body (see `InstrumentTile.onSheet`).
  final bool onSheet;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final border = error != null
        ? Border.all(color: t.lamp, width: 1.5)
        : focus.hasFocus
        ? Border.all(color: t.ink, width: 2)
        : null;
    final typed = controller.text.isNotEmpty;
    final field = TextField(
      key: fieldKey,
      controller: controller,
      focusNode: focus,
      autofocus: autofocus,
      keyboardType: keyboardType,
      onChanged: onChanged,
      textInputAction: TextInputAction.done,
      textCapitalization: capitalization,
      autocorrect: autocorrect,
      maxLines: 1,
      cursorColor: t.amber,
      // 1.3 is Geist's own: Material's 1.43 would leak into a Text with none
      style: StrumentoText.value.copyWith(color: t.ink, height: 1.3),
      decoration: InputDecoration(
        isCollapsed: true,
        border: InputBorder.none,
        focusedBorder: InputBorder.none,
        enabledBorder: InputBorder.none,
        filled: false,
        // A refused save says what is missing where the value goes.
        hintText: typed ? null : error ?? hint,
        hintStyle: StrumentoText.detail.copyWith(
          color: error != null ? t.lampText : t.soft,
        ),
      ),
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: focus.requestFocus,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: onSheet ? t.sheetTile : t.tile,
          borderRadius: BorderRadius.circular(22),
          border: border,
        ),
        child: SizedBox(
          height: height,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      typed && error != null ? error! : label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: StrumentoText.label.copyWith(
                        color: typed && error != null ? t.lampText : t.soft,
                        height: 1.3,
                      ),
                    ),
                    if (suffix == null)
                      field
                    else
                      Row(
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 14),
                            child: IntrinsicWidth(child: field),
                          ),
                          Flexible(
                            // the field's width keeps room for its caret: pull
                            // the text back so "24, da 95,80 €" reads as one
                            child: Transform.translate(
                              offset: const Offset(-4, 0),
                              child: Text(
                                suffix!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: StrumentoText.value.copyWith(
                                  color: t.ink,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              if (trailing != null)
                Positioned(
                  right: 10,
                  top: 0,
                  bottom: 0,
                  child: Center(child: trailing!),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The mark of a linked income: a dark disc with a chain.
class LinkDisc extends StatelessWidget {
  const LinkDisc({super.key});

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(color: t.keyFace, shape: BoxShape.circle),
      child: SizedBox(
        width: 30,
        height: 30,
        child: Icon(Icons.link, size: 16, color: t.onKey),
      ),
    );
  }
}
