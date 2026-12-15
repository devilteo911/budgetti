import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// The bar Movimenti shows while rows are selected: close, edit (one row),
/// select all, delete. Outside a selection the screen has no bar — its head is
/// part of the page. (Redrawn with the selection board, #67.)
class SelectionAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SelectionAppBar({
    super.key,
    required this.allTransactions,
    required this.selectedIds,
    required this.onClearSelection,
    required this.onDeleteSelected,
    required this.onEditSelected,
    required this.onSelectAll,
  });

  final List<Transaction> allTransactions;
  final Set<String> selectedIds;
  final VoidCallback onClearSelection;
  final VoidCallback onDeleteSelected;
  final void Function(List<Transaction>) onEditSelected;
  final VoidCallback onSelectAll;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final all = selectedIds.length == allTransactions.length;
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.close),
        tooltip: context.l10n.txClearSelection,
        onPressed: onClearSelection,
      ),
      title: Text(
        context.l10n.txSelected(selectedIds.length).toUpperCase(),
        style: GoogleFonts.jetBrainsMono(
          color: scheme.onSurface,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
      actions: [
        if (selectedIds.length == 1)
          IconButton(
            icon: Icon(Icons.edit, color: scheme.primary),
            tooltip: context.l10n.txEditSelected,
            onPressed: () => onEditSelected(allTransactions),
          ),
        IconButton(
          icon: Icon(
            all ? Icons.deselect_outlined : Icons.select_all,
            color: scheme.primary,
          ),
          tooltip: all ? context.l10n.txDeselectAll : context.l10n.txSelectAll,
          onPressed: onSelectAll,
        ),
        IconButton(
          icon: Icon(Icons.delete, color: scheme.error),
          tooltip: context.l10n.commonDelete,
          onPressed: onDeleteSelected,
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
