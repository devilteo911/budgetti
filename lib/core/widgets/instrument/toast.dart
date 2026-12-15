import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:flutter/material.dart';

/// The toast of the boards: a dark pill floating over the screen (in both
/// themes: the dark one is the key's face, with a hairline), "Annulla" in amber (or another [action], the one key the toast offers). [clearance] is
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
  return SnackBar(
    content: Text(message, style: StrumentoText.text.copyWith(color: t.onKey)),
    backgroundColor: t.keyFace,
    behavior: SnackBarBehavior.floating,
    margin: EdgeInsets.fromLTRB(14, 0, 14, clearance),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: BorderSide(color: t.onKey.withValues(alpha: 0.12)),
    ),
    duration: const Duration(seconds: 5),
    action: undo == null && action == null
        ? null
        : SnackBarAction(
            label: action?.label ?? context.l10n.detUndo,
            textColor: t.amber,
            onPressed: action?.onPressed ?? undo!,
          ),
  );
}
