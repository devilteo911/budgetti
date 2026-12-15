import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:flutter/material.dart';

/// The toast of the boards: an inverse pill floating over the screen, "Annulla"
/// in amber (or another [action], the one key the toast offers). [clearance] is
/// how far it stands above the bottom edge: a screen with a foot (the review
/// inbox's buttons) keeps it clear, so the next touch is not under it.
SnackBar instrumentToast(
  BuildContext context,
  String message, {
  VoidCallback? undo,
  ({String label, VoidCallback onPressed})? action,
  double clearance = 24,
}) {
  final t = StrumentoTokens.of(context);
  final light = Theme.of(context).brightness == Brightness.light;
  return SnackBar(
    content: Text(
      message,
      style: StrumentoText.text.copyWith(color: t.inverseText),
    ),
    backgroundColor: t.inverseFace,
    behavior: SnackBarBehavior.floating,
    margin: EdgeInsets.fromLTRB(14, 0, 14, clearance),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    duration: const Duration(seconds: 5),
    action: undo == null && action == null
        ? null
        : SnackBarAction(
            label: action?.label ?? context.l10n.detUndo,
            // Amber on the dark pill; on the light pill of the dark theme the
            // dark text, amber would not read.
            textColor: light ? t.amber : t.inverseText,
            onPressed: action?.onPressed ?? undo!,
          ),
  );
}
