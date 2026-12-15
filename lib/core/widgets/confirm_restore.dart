import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/widgets/instrument/confirm_sheet.dart';
import 'package:flutter/material.dart';

/// "Replace the data on this phone with a backup?": every restore asks this
/// before it touches anything, in a sheet whose deed button is the dark one
/// (what is lost cannot be got back). True if the owner says yes. A backup
/// [fromFile] is the Backup tab's own question, the board's "Importare il
/// backup?"; a Drive one (and the first sign-in's) keeps its older wording.
Future<bool> confirmRestore(BuildContext context, {bool fromFile = false}) {
  final l10n = context.l10n;
  return showConfirmSheet(
    context,
    title: fromFile ? l10n.intImportTitle : l10n.setRestoreConfirmTitle,
    body: fromFile ? l10n.intImportBody : l10n.setRestoreConfirmBody,
    cancelLabel: l10n.commonCancel,
    confirmLabel: fromFile ? l10n.intImport : l10n.setRestore,
  );
}
