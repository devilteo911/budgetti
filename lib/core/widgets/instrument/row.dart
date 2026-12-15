import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:flutter/material.dart';

/// The row of the settings lists: a [title] with a [subtitle] under it, a
/// [leading] picture (a disc with an icon) and a [trailing] thing (a chevron, a
/// value, an `InstrumentSwitch`), and a hairline to the next row unless it is the
/// [hairline]-less last. A touch anywhere on it is [onTap]; a screen reader
/// hears one node, a button. With [toggled] it is a switch instead, on or off
/// (and disabled with no [onTap]): the trailing groove is then only the picture
/// of the state, its `onChanged` null, and the row's words are its name.
class InstrumentRow extends StatelessWidget {
  const InstrumentRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.toggled,
    this.hairline = true,
    this.vertical = 8,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool? toggled;
  final bool hairline;

  /// The room above and below the words: the lists' 8, 11 for the board's taller
  /// switch rows.
  final double vertical;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: onTap == null ? 0 : 48),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: vertical),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: StrumentoText.detail.copyWith(
                      color: t.ink,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: StrumentoText.label.copyWith(
                        color: t.soft,
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          ],
        ),
      ),
    );

    return MergeSemantics(
      child: Semantics(
        button: toggled == null && onTap != null,
        toggled: toggled,
        enabled: toggled == null ? null : onTap != null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Pressable(
              onPressed: onTap,
              pressedScale: 1,
              builder: (context, pressed) => Opacity(
                // a switch that cannot be turned is faded, like a tile that is off
                opacity: pressed
                    ? 0.6
                    : toggled != null && onTap == null
                    ? 0.5
                    : 1,
                child: content,
              ),
            ),
            if (hairline)
              ColoredBox(
                color: t.ink.withValues(alpha: 0.1),
                child: const SizedBox(height: 1, width: double.infinity),
              ),
          ],
        ),
      ),
    );
  }
}
