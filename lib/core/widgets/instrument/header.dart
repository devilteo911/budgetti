import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:flutter/material.dart';

/// The head of a screen opened from another: a back key, the title in the
/// middle, and one key at the other end if the screen has an action.
class InstrumentHeader extends StatelessWidget {
  const InstrumentHeader({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
  });

  final String title;

  /// Closes the screen unless the caller says otherwise.
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            RoundKey(
              icon: Icons.chevron_left,
              label: MaterialLocalizations.of(context).backButtonTooltip,
              size: 36,
              tone: RoundKeyTone.light,
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: StrumentoText.value.copyWith(
                  fontWeight: FontWeight.w600,
                  color: t.ink,
                ),
              ),
            ),
            SizedBox(width: 48, child: trailing),
          ],
        ),
      ),
    );
  }
}
