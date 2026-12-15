import 'package:budgetti/core/widgets/discard_guard.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/app_sheet.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/sheet_handle.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// What a test finds in the entry sheet by.
class PivaEntryKeys {
  PivaEntryKeys._();

  static const field = Key('piva-entry-field');
  static const done = Key('piva-entry-done');
  static const suggestion = Key('piva-entry-suggestion');
  static const note = Key('piva-entry-note');
}

/// A small entry over a tile of the profile or the deadline: a title, one field
/// that looks like a tile's value, a line under it and *Fatto*. The keyboard is
/// the field's own (digits and a point for a number, letters for a name), which
/// is what the profile's ATECO code and its names need and a keypad cannot type.
/// Answers the text on *Fatto* (or the keyboard's own), null when the sheet is
/// let go. [noteOf] is the line under the field, asked of what is typed so far;
/// a [suggestion] is a value offered with its own button ("Usalo").
// ponytail: one text-field sheet for the nine fields of the profile and the
// note of a deadline; a keypad sheet for the numbers is the upgrade if typing
// them on the system keyboard feels heavy on the device.
Future<String?> showPivaEntry(
  BuildContext context, {
  required String title,
  required String initial,
  TextInputType? keyboardType,
  TextCapitalization capitalization = TextCapitalization.none,
  List<TextInputFormatter>? formatters,
  String? hint,
  String? Function(String typed)? noteOf,
  ({String label, String value})? Function(String typed)? suggestionOf,
}) => showAppSheet<String>(
  context,
  isScrollControlled: true,
  enableDrag: false,
  builder: (_) => _EntrySheet(
    title: title,
    initial: initial,
    keyboardType: keyboardType,
    capitalization: capitalization,
    formatters: formatters,
    hint: hint,
    noteOf: noteOf,
    suggestionOf: suggestionOf,
  ),
);

class _EntrySheet extends StatefulWidget {
  const _EntrySheet({
    required this.title,
    required this.initial,
    required this.keyboardType,
    required this.capitalization,
    required this.formatters,
    required this.hint,
    required this.noteOf,
    required this.suggestionOf,
  });

  final String title;
  final String initial;
  final TextInputType? keyboardType;
  final TextCapitalization capitalization;
  final List<TextInputFormatter>? formatters;
  final String? hint;
  final String? Function(String typed)? noteOf;
  final ({String label, String value})? Function(String typed)? suggestionOf;

  @override
  State<_EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends State<_EntrySheet> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _done() => Navigator.of(context).pop(_controller.text);

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final note = widget.noteOf?.call(_controller.text);
    final suggestion = widget.suggestionOf?.call(_controller.text);
    return DiscardGuard(
      isDirty: () => _controller.text != widget.initial,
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
            DecoratedBox(
              decoration: BoxDecoration(
                color: t.sheetTile,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                // the title above is the field's name for a screen reader
                child: Semantics(
                  label: widget.title,
                  child: TextField(
                    key: PivaEntryKeys.field,
                    controller: _controller,
                    autofocus: true,
                    keyboardType: widget.keyboardType,
                    textCapitalization: widget.capitalization,
                    inputFormatters: widget.formatters,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _done(),
                    maxLines: 1,
                    cursorColor: t.amber,
                    style: StrumentoText.value.copyWith(color: t.ink),
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      hintText: widget.hint,
                      hintStyle: StrumentoText.value.copyWith(color: t.soft),
                    ),
                  ),
                ),
              ),
            ),
            if (note != null) ...[
              const SizedBox(height: 10),
              Text(
                note,
                key: PivaEntryKeys.note,
                style: StrumentoText.label.copyWith(color: t.soft, height: 1.4),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                if (suggestion != null) ...[
                  Expanded(
                    flex: 5,
                    child: BarButton(
                      key: PivaEntryKeys.suggestion,
                      label: suggestion.label,
                      tone: BarButtonTone.secondary,
                      onSheet: true,
                      onPressed: () => setState(
                        () => _controller.value = TextEditingValue(
                          text: suggestion.value,
                          selection: TextSelection.collapsed(
                            offset: suggestion.value.length,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  flex: 8,
                  child: BarButton(
                    key: PivaEntryKeys.done,
                    label: l10n.addDone,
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
