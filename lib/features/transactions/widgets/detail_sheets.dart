import 'package:budgetti/core/detail_rules.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/app_sheet.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/choice_sheet.dart'
    show ChoiceRow;
import 'package:budgetti/core/widgets/instrument/confirm_sheet.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/sheet_handle.dart';
import 'package:budgetti/features/transactions/widgets/add_panels.dart'
    show reimburseTitle;
import 'package:budgetti/models/installment.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// What a test finds the "Collega un rimborso" sheet's button and rows by.
const linkSheetButtonKey = Key('link-sheet-button');
Key linkSheetRowKey(String id) => ValueKey('link-row-$id');

/// The sheets the detail opens: link a reimbursement, pick a plan, give up the
/// rest. Each answers once and closes; nothing is written here.

/// "Collega un rimborso": the free incomes, the first with the right amount
/// already chosen. The id of the income picked, or null.
Future<String?> showLinkReimbursementSheet(
  BuildContext context, {
  required double outstanding,
  required List<Transaction> incomes,
  required NumberFormat currency,
  required String Function(String accountId) accountName,
  required DateTime now,
}) => showAppSheet<String>(
  context,
  isScrollControlled: true,
  builder: (_) => _LinkSheet(
    outstanding: outstanding,
    candidates: reimbursementCandidates(incomes, outstanding: outstanding),
    currency: currency,
    accountName: accountName,
    now: now,
  ),
);

class _LinkSheet extends StatefulWidget {
  const _LinkSheet({
    required this.outstanding,
    required this.candidates,
    required this.currency,
    required this.accountName,
    required this.now,
  });

  final double outstanding;
  final ({List<Transaction> rows, String? preselected}) candidates;
  final NumberFormat currency;
  final String Function(String accountId) accountName;
  final DateTime now;

  @override
  State<_LinkSheet> createState() => _LinkSheetState();
}

class _LinkSheetState extends State<_LinkSheet> {
  late String? _chosen = widget.candidates.preselected;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    String when(DateTime d) => DateUtils.isSameDay(d, widget.now)
        ? l10n.movToday.toLowerCase()
        : DateFormat('d MMMM', locale).format(d);
    final rows = widget.candidates.rows;
    return Padding(
      padding: EdgeInsets.fromLTRB(22, 0, 22, sheetBottomPadding(context)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SheetHandle(),
          const SizedBox(height: 18),
          Text(
            l10n.detLinkTitle,
            style: StrumentoText.name.copyWith(
              color: t.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            rows.isEmpty
                ? l10n.detLinkNone
                // A settled (or over-paid) expense has nothing missing to name.
                : widget.outstanding < 0.005
                ? l10n.detLinkBodyDone
                : l10n.detLinkBody(widget.currency.format(widget.outstanding)),
            style: StrumentoText.detail.copyWith(
              color: t.ink.withValues(alpha: 0.7),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final income in rows)
                  ChoiceRow(
                    key: linkSheetRowKey(income.id),
                    title: reimburseTitle(income),
                    subtitle:
                        '${widget.accountName(income.accountId)}, ${when(income.date)}',
                    amount: '+${plainMoney(widget.currency, income.amount)}',
                    ring: true,
                    on: income.id == _chosen,
                    onPressed: () => setState(() => _chosen = income.id),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          BarButton(
            key: linkSheetButtonKey,
            label: l10n.txAttach,
            wide: true,
            onPressed: _chosen == null
                ? null
                : () => Navigator.of(context).pop(_chosen),
          ),
        ],
      ),
    );
  }
}

/// The plans to pick a rata from: the id of the one tapped, or null.
Future<String?> showPlanPickerSheet(
  BuildContext context, {
  required List<Installment> plans,
  required NumberFormat currency,
}) => showAppSheet<String>(
  context,
  isScrollControlled: true,
  builder: (context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(22, 0, 22, sheetBottomPadding(context)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SheetHandle(),
          const SizedBox(height: 18),
          Text(
            l10n.txInstallment,
            style: StrumentoText.name.copyWith(
              color: t.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          if (plans.isEmpty)
            Text(
              l10n.detNoPlans,
              style: StrumentoText.detail.copyWith(color: t.soft),
            ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final plan in plans)
                  ChoiceRow(
                    key: ValueKey('plan-row-${plan.id}'),
                    title: plan.description,
                    subtitle: l10n.detPlanFigures(
                      plan.installmentCount,
                      currency.format(plan.amountPerInstallment),
                    ),
                    onPressed: () => Navigator.of(context).pop(plan.id),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  },
);

/// "Rinunciare al resto?": what it costs in words, the owner's share before and
/// after, and the deed in amber. True once confirmed.
Future<bool> showGiveUpSheet(
  BuildContext context, {
  required ({double yours, double becomes, double givenUp}) preview,
  required String title,
  required NumberFormat currency,
}) {
  final l10n = context.l10n;
  return showConfirmSheet(
    context,
    title: l10n.txGiveUpRestTitle,
    body: l10n.txGiveUpRestBody(currency.format(preview.givenUp), title),
    cancelLabel: l10n.commonCancel,
    confirmLabel: l10n.txGiveUp,
    confirmTone: BarButtonTone.action,
    figures: _GiveUpFigures(preview: preview, currency: currency),
  );
}

class _GiveUpFigures extends StatelessWidget {
  const _GiveUpFigures({required this.preview, required this.currency});

  final ({double yours, double becomes, double givenUp}) preview;
  final NumberFormat currency;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final soft = StrumentoText.label.copyWith(color: t.soft);
    Widget column(
      String label,
      double value, {
      required Color color,
      required CrossAxisAlignment align,
    }) => Column(
      crossAxisAlignment: align,
      children: [
        Text(label, style: soft),
        const SizedBox(height: 4),
        Text(
          plainMoney(currency, value),
          style: StrumentoText.figureSheet.copyWith(fontSize: 28, color: color),
        ),
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.sheetTile,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
        child: Row(
          children: [
            column(
              l10n.detYourShare,
              preview.yours,
              color: t.soft,
              align: CrossAxisAlignment.start,
            ),
            const Spacer(),
            Icon(Icons.chevron_right, color: t.soft),
            const Spacer(),
            column(
              l10n.detBecomes,
              preview.becomes,
              color: t.ink,
              align: CrossAxisAlignment.end,
            ),
          ],
        ),
      ),
    );
  }
}
