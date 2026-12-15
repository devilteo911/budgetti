import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/app_sheet.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/sheet_handle.dart';
import 'package:flutter/material.dart';

/// A question that cannot be taken back, in a sheet: what will happen, and two
/// buttons, the way out on the left and the deed, with its lamp, on the right.
/// True if the deed is confirmed; a swipe away or a tap outside is a no.
Future<bool> showConfirmSheet(
  BuildContext context, {
  required String title,
  required String body,
  required String cancelLabel,
  required String confirmLabel,
  Widget? figures,
  BarButtonTone confirmTone = BarButtonTone.irreversible,
}) async {
  final yes = await showAppSheet<bool>(
    context,
    builder: (_) => ConfirmSheet(
      title: title,
      body: body,
      cancelLabel: cancelLabel,
      confirmLabel: confirmLabel,
      figures: figures,
      confirmTone: confirmTone,
    ),
  );
  return yes ?? false;
}

class ConfirmSheet extends StatelessWidget {
  const ConfirmSheet({
    super.key,
    required this.title,
    required this.body,
    required this.cancelLabel,
    required this.confirmLabel,
    this.figures,
    this.confirmTone = BarButtonTone.irreversible,
  });

  /// What a test finds the sheet by.
  static const sheetKey = Key('confirm-sheet');

  final String title;
  final String body;
  final String cancelLabel;
  final String confirmLabel;

  /// What the deed changes, between the question and the buttons (the owner's
  /// share before and after): the board's "Rinunciare al resto?".
  final Widget? figures;

  /// The deed's button: dark with its lamp for what is lost, amber for what is
  /// only given up.
  final BarButtonTone confirmTone;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Padding(
      key: sheetKey,
      padding: EdgeInsets.fromLTRB(22, 0, 22, sheetBottomPadding(context)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SheetHandle(),
          const SizedBox(height: 18),
          Text(
            title,
            style: StrumentoText.name.copyWith(
              color: t.ink,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 11),
          Text(
            body,
            style: StrumentoText.detail.copyWith(
              color: t.ink.withValues(alpha: 0.7),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 15),
          if (figures != null) ...[figures!, const SizedBox(height: 15)],
          Row(
            children: [
              Flexible(
                flex: 5,
                child: BarButton(
                  label: cancelLabel,
                  tone: BarButtonTone.secondary,
                  onSheet: true,
                  wide: true,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                flex: 7,
                child: BarButton(
                  label: confirmLabel,
                  tone: confirmTone,
                  wide: true,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
