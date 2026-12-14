import 'package:budgetti/core/l10n.dart';
import 'package:flutter/material.dart';

/// "Replace the data on this phone with a backup?": every restore asks this
/// before it touches anything. True if the owner says yes.
Future<bool> confirmRestore(BuildContext context) async {
  final l10n = context.l10n;
  final restore = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.setRestoreConfirmTitle),
      content: Text(l10n.setRestoreConfirmBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(ctx).colorScheme.error,
          ),
          child: Text(l10n.setRestore),
        ),
      ],
    ),
  );
  return restore ?? false;
}
