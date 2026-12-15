import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/app_sheet.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:flutter/material.dart';

/// The head of Movimenti while rows are selected: the cross that ends the
/// selection and how many there are, where the search and the ruler were.
class SelectionHeader extends StatelessWidget {
  const SelectionHeader({
    super.key,
    required this.count,
    required this.onClose,
  });

  /// What a test finds the cross by.
  static const closeKey = Key('selection-close');

  final int count;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 26, 20),
        child: Row(
          children: [
            RoundKey(
              key: closeKey,
              icon: Icons.close,
              label: l10n.txClearSelection,
              tone: RoundKeyTone.light,
              onPressed: onClose,
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                l10n.movSelected(count),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: StrumentoText.name.copyWith(
                  color: t.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The bar that takes the bottom bar's place while rows are selected: select
/// them all, or delete them. There is no edit here: a row is edited from its page.
class SelectionBar extends StatelessWidget {
  const SelectionBar({
    super.key,
    required this.allSelected,
    required this.onToggleAll,
    required this.onDelete,
  });

  final bool allSelected;
  final VoidCallback onToggleAll;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.sheet,
        border: Border(top: BorderSide(color: t.ink.withValues(alpha: 0.08))),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(14, 12, 14, sheetBottomPadding(context)),
        child: Row(
          children: [
            Expanded(
              child: BarButton(
                label: allSelected ? l10n.txDeselectAll : l10n.txSelectAll,
                tone: BarButtonTone.secondary,
                onSheet: true,
                wide: true,
                onPressed: onToggleAll,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: BarButton(
                label: l10n.commonDelete,
                tone: BarButtonTone.irreversible,
                wide: true,
                onPressed: onDelete,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
