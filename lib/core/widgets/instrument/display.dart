import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart' show centsRatio;
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:flutter/material.dart';

/// The display: the one figure of a screen, on its own panel, with a lamp that
/// is lit only when the figure needs a decision. No [figure] is a display with
/// no data (dashes, never a zero); [editing] puts the amber caret after it.
class InstrumentDisplay extends StatelessWidget {
  const InstrumentDisplay({
    super.key,
    required this.label,
    this.figure,
    this.unit,
    this.title,
    this.caption,
    this.footer,
    this.lamp = false,
    this.counter,
    this.captionAlert = false,
    this.editing = false,
    this.figureStyle,
    this.figureGap = 14,
    this.titleGap = 10,
    this.lead,
    this.smallCents = false,
    this.tightFigure = false,
  });

  /// What the panel is called in tests.
  static const faceKey = Key('display-face');
  static const caretKey = Key('display-caret');

  static const _noData = '––,––';

  final String label;
  final String? figure;

  /// Beside the figure, at the right edge ("€").
  final String? unit;

  /// Under the figure, bold: what the figure is ("Vega Carburanti").
  final String? title;

  /// Under the figure and the title ("liberi a dicembre").
  final String? caption;

  /// Under the caption: a ruler.
  final Widget? footer;
  final bool lamp;

  /// A short word at the label's end, where the lamp stands while it is out:
  /// where the owner is in a queue ("1 di 3"). A lit lamp stays beside it.
  final String? counter;

  /// The [caption] says what to correct, in the lamp colour.
  final bool captionAlert;
  final bool editing;

  /// The figure's size; the sheet's figure (46) unless the screen asks for more.
  final TextStyle? figureStyle;

  /// The space from the label to the figure, and from the figure to the [title]:
  /// measured on the board of each screen (a 62 figure sits lower in its panel
  /// than a 72 one).
  final double figureGap;
  final double titleGap;

  /// Takes the room a figure keeps under its digits (a 63 line box is mostly
  /// descender), so a caption sits right under it, as on the boards of the
  /// import preview, the last sync and the last backup.
  final bool tightFigure;

  /// A picture before the figure, when the figure is a name ("Ristoranti" with
  /// its icon).
  final Widget? lead;

  /// The cents of the [figure] ("12.480,32") are drawn small, as the Home's
  /// balance is. A figure with no cents is left as it is.
  final bool smallCents;

  /// The figure as a Text, its last two digits small when [smallCents] and it
  /// ends in a separator and two digits.
  Widget _figure(String text, TextStyle style, {required bool split}) {
    final cut = text.lastIndexOf(RegExp('[.,]'));
    if (!smallCents || !split || cut < 0 || text.length - cut != 3) {
      return Text(text, maxLines: 1, style: style);
    }
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text.substring(0, cut)),
          TextSpan(
            text: text.substring(cut),
            style: TextStyle(fontSize: style.fontSize! * centsRatio),
          ),
        ],
      ),
      maxLines: 1,
      style: style,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final figureText = figureStyle ?? StrumentoText.figureSheet;
    final soft = StrumentoText.label.copyWith(color: t.soft);

    return MergeSemantics(
      child: DecoratedBox(
        key: faceKey,
        decoration: BoxDecoration(
          color: t.screen,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(child: Text(label, style: soft)),
                  if (counter != null) ...[
                    Text(counter!, style: soft),
                    if (lamp) ...[
                      const SizedBox(width: 8),
                      const Lamp(on: true),
                    ],
                  ] else
                    Lamp(on: lamp),
                ],
              ),
              SizedBox(height: figureGap),
              _Trim(
                tight: tightFigure,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (lead != null) ...[lead!, const SizedBox(width: 16)],
                    // The figure takes the room the unit leaves and shrinks to it: a
                    // big one (72) must not be cut in half by a spacer's flex.
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _figure(
                              figure ?? _noData,
                              split: figure != null,
                              figureText.copyWith(
                                height: 1,
                                color: figure == null
                                    ? t.soft.withValues(alpha: 0.35)
                                    : t.ink,
                              ),
                            ),
                            if (editing)
                              Padding(
                                padding: const EdgeInsets.only(left: 3),
                                child: ColoredBox(
                                  key: caretKey,
                                  color: t.amber,
                                  child: SizedBox(
                                    width: 2,
                                    height:
                                        (figureText.fontSize ??
                                            StrumentoText
                                                .figureSheet
                                                .fontSize!) *
                                        0.7,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (unit != null)
                      Text(
                        unit!,
                        style: StrumentoText.name.copyWith(
                          color: t.soft,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                  ],
                ),
              ),
              if (title != null) ...[
                SizedBox(height: titleGap),
                Text(
                  title!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: StrumentoText.name.copyWith(
                    color: t.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (caption != null) ...[
                SizedBox(height: title != null ? 4 : 7),
                Text(
                  caption!,
                  style: captionAlert ? soft.copyWith(color: t.lampText) : soft,
                ),
              ],
              if (footer != null) ...[const SizedBox(height: 14), footer!],
            ],
          ),
        ),
      ),
    );
  }
}

/// A box that stops short of its child's bottom edge when [tight]: the child
/// still paints whole, the next widget just starts closer.
class _Trim extends StatelessWidget {
  const _Trim({required this.tight, required this.child});

  final bool tight;
  final Widget child;

  @override
  Widget build(BuildContext context) => tight
      ? Align(
          alignment: Alignment.topLeft,
          // ponytail: 0.8 of a 63 line box ends at the digits' baseline; a
          // figure whose line box is a different share needs its own factor
          heightFactor: 0.8,
          child: child,
        )
      : child;
}
