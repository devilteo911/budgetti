import 'package:budgetti/core/widgets/discard_guard.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/app_sheet.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/sheet_handle.dart';
import 'package:budgetti/features/transactions/widgets/add_parts.dart'
    show DescriptionTile;
import 'package:flutter/material.dart';

/// What a test finds in the sheet by.
class FieldsSheetKeys {
  FieldsSheetKeys._();

  static Key field(int i) => ValueKey('fields-sheet-field-$i');
  static const done = Key('fields-sheet-done');
  static const cancel = Key('fields-sheet-cancel');
}

/// One text field of [showFieldsSheet]: what it is called, what it starts with
/// and, empty, what it suggests.
class SheetField {
  const SheetField({
    required this.label,
    this.initial = '',
    this.hint,
    this.keyboardType,
  });

  final String label;
  final String initial;
  final String? hint;
  final TextInputType? keyboardType;
}

/// A small sheet of text fields and one amber key: the server's address, the
/// spreadsheet to sync, the days to scan. Answers what was typed, a field each
/// and trimmed, on the key; null when the sheet is let go. The fields are
/// addresses, ids and numbers: no capital letter, no autocorrect.
// ponytail: no validation here: each caller knows what an empty or odd answer
// means for it (an empty host falls back to the default, a zero is refused).
Future<List<String>?> showFieldsSheet(
  BuildContext context, {
  required String title,
  required List<SheetField> fields,
  required String confirmLabel,
}) => showAppSheet<List<String>>(
  context,
  isScrollControlled: true,
  enableDrag: false,
  builder: (_) =>
      _FieldsSheet(title: title, fields: fields, confirmLabel: confirmLabel),
);

class _FieldsSheet extends StatefulWidget {
  const _FieldsSheet({
    required this.title,
    required this.fields,
    required this.confirmLabel,
  });

  final String title;
  final List<SheetField> fields;
  final String confirmLabel;

  @override
  State<_FieldsSheet> createState() => _FieldsSheetState();
}

class _FieldsSheetState extends State<_FieldsSheet> {
  late final _controllers = [
    for (final f in widget.fields) TextEditingController(text: f.initial),
  ];
  late final _focus = [for (final _ in widget.fields) FocusNode()];

  @override
  void initState() {
    super.initState();
    for (final f in _focus) {
      f.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focus) {
      f.dispose();
    }
    super.dispose();
  }

  void _done() =>
      Navigator.of(context).pop([for (final c in _controllers) c.text.trim()]);

  bool get _typed =>
      _controllers.indexed.any((e) => e.$2.text != widget.fields[e.$1].initial);

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return DiscardGuard(
      isDirty: () => _typed,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          22,
          0,
          22,
          MediaQuery.viewInsetsOf(context).bottom + sheetBottomPadding(context),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            const SizedBox(height: 18),
            Text(
              widget.title,
              style: StrumentoText.name.copyWith(
                color: t.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < widget.fields.length; i++) ...[
              DescriptionTile(
                fieldKey: FieldsSheetKeys.field(i),
                controller: _controllers[i],
                focus: _focus[i],
                label: widget.fields[i].label,
                hint: widget.fields[i].hint,
                keyboardType: widget.fields[i].keyboardType,
                height: 66,
                autofocus: i == 0,
                onSheet: true,
                capitalization: TextCapitalization.none,
                autocorrect: false,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 6),
            // the board's pair: the quiet way out and the amber answer
            Row(
              children: [
                Flexible(
                  flex: 5,
                  child: BarButton(
                    key: FieldsSheetKeys.cancel,
                    label: context.l10n.commonCancel,
                    tone: BarButtonTone.secondary,
                    onSheet: true,
                    wide: true,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  flex: 7,
                  child: BarButton(
                    key: FieldsSheetKeys.done,
                    label: widget.confirmLabel,
                    wide: true,
                    onPressed: _done,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
