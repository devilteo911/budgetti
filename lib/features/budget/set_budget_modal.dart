import 'dart:async';

import 'package:budgetti/core/add_rules.dart';
import 'package:budgetti/core/budget_rules.dart';
import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/app_sheet.dart';
import 'package:budgetti/core/widgets/discard_guard.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/keypad.dart';
import 'package:budgetti/core/widgets/instrument/sheet_handle.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/features/budget/widgets/budget_disc.dart';
import 'package:budgetti/models/budget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// What a test finds in the sheet by.
class LimitKeys {
  LimitKeys._();

  /// The figure being typed, and the line under it.
  static const figure = Key('limit-figure');
  static const caption = Key('limit-caption');
}

/// *Limite di una categoria* (`KitRate.png`): the monthly limit of one category,
/// typed on the keypad of Aggiungi. *Aggiorna* (*Salva* for a limit that is not
/// there yet) saves it, *Rimuovi* (only while there is one) takes it away. The
/// writes are the old sheet's: `upsertBudget` and `deleteBudget`. A refusal or a
/// failed write is said where the amount is, in the lamp colour: a toast would
/// be drawn behind the sheet.
class SetBudgetModal extends ConsumerStatefulWidget {
  const SetBudgetModal({
    super.key,
    required this.categoryName,
    required this.currentLimit,
    this.now,
  });

  final String categoryName;

  /// 0 = the category has no limit yet.
  final double currentLimit;

  /// Today, for the tests; the clock otherwise.
  final DateTime? now;

  @override
  ConsumerState<SetBudgetModal> createState() => _SetBudgetModalState();
}

class _SetBudgetModalState extends ConsumerState<SetBudgetModal> {
  /// The amount as the keypad holds it, always with a dot.
  late String _typed = limitEntryText(widget.currentLimit);

  /// What the sheet opened on: the discard guard asks only if it moved.
  String get _openedWith => limitEntryText(widget.currentLimit);

  bool _busy = false;
  LimitIssue? _refusal;

  /// A failed write, said where the amount is.
  String? _error;

  bool get _hasLimit => widget.currentLimit > 0;

  void _key(String key) => setState(() {
    _typed = pressAmountKey(_typed, key);
    _refusal = null;
    _error = null;
  });

  /// Closes the sheet and says what was done on the screen under it.
  void _done(String message, {VoidCallback? undo}) {
    final messenger = ScaffoldMessenger.of(context);
    final toast = instrumentToast(context, message, undo: undo);
    Navigator.of(context).pop();
    messenger.showSnackBar(toast);
  }

  Future<void> _write(
    Future<void> Function() write,
    String done, {
    VoidCallback? undo,
  }) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await write();
      if (mounted) _done(done, undo: undo);
    } catch (e, st) {
      if (mounted) {
        setState(
          () =>
              _error = context.l10n.budgetSaveError(errorText(context, e, st)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() {
    final issue = limitIssue(_typed);
    if (issue != null) {
      setState(() => _refusal = issue);
      return Future.value();
    }
    return _write(
      () => ref
          .read(financeServiceProvider)
          .upsertBudget(
            Budget(
              id: '',
              userId: '',
              category: widget.categoryName,
              limit: amountOf(_typed),
            ),
          ),
      context.l10n.budgetUpdated,
    );
  }

  /// Delete the rows: saving a limit of 0 left a budget that read as set. The
  /// toast's *Annulla* sets the limit back (the service is read now: the sheet
  /// is gone when it is touched).
  Future<void> _clear() {
    final finance = ref.read(financeServiceProvider);
    final category = widget.categoryName;
    final limit = widget.currentLimit;
    return _write(
      () => finance.deleteBudget(category),
      context.l10n.budgetCleared,
      // ponytail: a failed undo write is not reported (a local insert).
      undo: () => unawaited(
        finance.upsertBudget(
          Budget(id: '', userId: '', category: category, limit: limit),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final currency = ref.watch(currencyProvider);
    final decimal = NumberFormat.decimalPattern(locale).symbols.DECIMAL_SEP;
    final today = widget.now ?? DateTime.now();
    final month = DateFormat('MMMM', locale).format(today);
    final spent = spentIn(
      widget.categoryName,
      ref.watch(budgetStatsProvider).value ?? const {},
    );
    final icon =
        ref.watch(categoryIconCacheProvider)[widget.categoryName] ??
        Icons.label_outline;

    final soft = StrumentoText.label.copyWith(color: t.soft);
    final (caption, isError) = switch ((_error, _refusal)) {
      (final e?, _) => (e, true),
      (_, LimitIssue.empty) => (l10n.budgetEnterLimit, true),
      (_, LimitIssue.notPositive) => (l10n.budgetMustBePositive, true),
      _ => (
        spent > 0
            ? l10n.budgetSpentThisMonth(bareMoney(currency, spent), month)
            : l10n.budgetNothingSpent(month),
        false,
      ),
    };

    return DiscardGuard(
      isDirty: () => _typed != _openedWith,
      child: Padding(
        padding: EdgeInsets.fromLTRB(14, 0, 14, sheetBottomPadding(context)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SheetHandle(),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BudgetDisc(icon: icon),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.categoryName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: StrumentoText.section.copyWith(
                          color: t.ink,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        l10n.budgetMonthlyLimit,
                        style: soft.copyWith(height: 1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _Amount(
              text: _typed.isEmpty ? null : _typed.replaceAll('.', decimal),
              noFigure: '––$decimal––',
              unit: currency.currencySymbol,
            ),
            const SizedBox(height: 2),
            Semantics(
              liveRegion: true,
              child: Text(
                caption,
                key: LimitKeys.caption,
                style: StrumentoText.detail.copyWith(
                  color: isError ? t.lampText : t.soft,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Keypad(
              decimal: decimal,
              onKey: _key,
              onScan: _busy ? null : _clear,
              showScan: _hasLimit,
              scanText: l10n.budgetClear,
              onSave: _busy ? null : _save,
              saveLabel: _hasLimit ? l10n.budgetUpdate : l10n.commonSave,
              scanLabel: l10n.budgetClear,
              backLabel: l10n.addBackspace,
            ),
          ],
        ),
      ),
    );
  }
}

/// The amount being typed: big, with the amber caret after it and the currency
/// at the far edge. No [text] is dashes, never a zero.
class _Amount extends StatelessWidget {
  const _Amount({
    required this.text,
    required this.noFigure,
    required this.unit,
  });

  final String? text;
  final String noFigure;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final style = StrumentoText.figure.copyWith(
      height: 1,
      letterSpacing: -6,
      color: text == null ? t.soft.withValues(alpha: 0.35) : t.ink,
    );
    return MergeSemantics(
      child: Row(
        key: LimitKeys.figure,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // A long amount shrinks to the room it has.
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  // the tracking also takes 3 off the first glyph's side
                  const SizedBox(width: 3),
                  Text(text ?? noFigure, maxLines: 1, style: style),
                  Padding(
                    padding: const EdgeInsets.only(left: 7),
                    child: ColoredBox(
                      color: t.amber,
                      child: const SizedBox(width: 2, height: 48),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Padding(
            // the board sets the sign low, near the digits' baseline
            padding: const EdgeInsets.only(top: 16),
            child: Text(
              unit,
              style: StrumentoText.name.copyWith(
                fontSize: 24,
                color: t.soft,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
