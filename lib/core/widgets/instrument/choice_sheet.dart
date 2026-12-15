import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/app_sheet.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:budgetti/core/widgets/instrument/sheet_handle.dart';
import 'package:flutter/material.dart';

/// What a test finds a row of [showChoiceSheet] by: the id of the option.
Key choiceRowKey(String id) => ValueKey('choice-row-$id');

/// The row that says "none" at the top of [showChoiceSheet].
const choiceNoneKey = Key('choice-none');

/// One thing a sheet offers: what it is called, a line under it, an amount.
class ChoiceOption {
  const ChoiceOption({
    required this.id,
    required this.title,
    this.subtitle,
    this.amount,
  });

  final String id;
  final String title;
  final String? subtitle;
  final String? amount;
}

/// A list to choose one from, in a sheet: touching a row chooses it and closes.
/// Answers null when the sheet is let go, `(id: null)` for the [noneLabel] row
/// (no row of its own when it is null) and `(id: …)` for an option. [selectedId]
/// is outlined. No [options] and no [noneLabel]: [emptyLabel] says so.
Future<({String? id})?> showChoiceSheet(
  BuildContext context, {
  required String title,
  required List<ChoiceOption> options,
  String? selectedId,
  String? noneLabel,
  String? emptyLabel,
}) => showAppSheet<({String? id})>(
  context,
  isScrollControlled: true,
  builder: (context) {
    final t = StrumentoTokens.of(context);
    return Padding(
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
            ),
          ),
          const SizedBox(height: 12),
          if (options.isEmpty && noneLabel == null && emptyLabel != null)
            Text(
              emptyLabel,
              style: StrumentoText.detail.copyWith(color: t.soft),
            ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                if (noneLabel != null)
                  ChoiceRow(
                    key: choiceNoneKey,
                    title: noneLabel,
                    on: selectedId == null,
                    onPressed: () => Navigator.of(context).pop((id: null)),
                  ),
                for (final o in options)
                  ChoiceRow(
                    key: choiceRowKey(o.id),
                    title: o.title,
                    subtitle: o.subtitle,
                    amount: o.amount,
                    on: o.id == selectedId,
                    onPressed: () => Navigator.of(context).pop((id: o.id)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  },
);

/// A row of a sheet that offers things: its [title], a line under it, and at
/// the end an [amount] and, when the sheet takes several touches to choose, a
/// [ring] that fills for the chosen one. [on] outlines the row in ink: the one
/// that is chosen, or in use.
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.onPressed,
    this.amount,
    this.ring = false,
    this.on = false,
  });

  final String title;
  final String? subtitle;
  final String? amount;
  final bool ring;
  final bool on;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Semantics(
      button: true,
      selected: on,
      label: [title, ?subtitle, ?amount].join(', '),
      onTap: onPressed,
      excludeSemantics: true,
      child: Pressable(
        onPressed: onPressed,
        pressedScale: 0.99,
        builder: (context, pressed) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: on ? t.ink : Colors.transparent,
                width: 2,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: StrumentoText.value.copyWith(
                            color: t.ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: StrumentoText.label.copyWith(color: t.soft),
                          ),
                      ],
                    ),
                  ),
                  if (amount != null)
                    Text(
                      amount!,
                      style: StrumentoText.value.copyWith(
                        color: t.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (ring) ...[
                    const SizedBox(width: 12),
                    SizedBox.square(
                      dimension: 26,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: on ? t.keyFace : null,
                          border: on
                              ? null
                              : Border.all(
                                  color: t.soft.withValues(alpha: 0.5),
                                  width: 1.5,
                                ),
                        ),
                        child: on
                            ? Icon(Icons.check, size: 16, color: t.onKey)
                            : null,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
