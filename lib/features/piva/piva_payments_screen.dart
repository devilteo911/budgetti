import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/piva_rules.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/choice_sheet.dart';
import 'package:budgetti/core/widgets/instrument/confirm_sheet.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/features/piva/piva_format.dart';
import 'package:budgetti/features/piva/piva_parts.dart';
import 'package:budgetti/features/transactions/widgets/add_panels.dart'
    show reimburseTitle;
import 'package:budgetti/models/piva.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What a test finds on the screen by.
class PivaPaymentsKeys {
  PivaPaymentsKeys._();

  static const attach = Key('piva-pay-attach');
  static const settle = Key('piva-pay-settle');
  static Key unlink(String id) => ValueKey('piva-pay-unlink-$id');
}

/// *Pagamenti*: the expenses of the ledger that pay one tax commitment, in full
/// or a part at a time. The display says what is left; the sheet lists what was
/// paid, links one more, and closes the commitment at what was really paid
/// (*Considera saldata*). It reads the live calendar, so a link shows at once.
/// Pops `true` when the commitment was closed: the amounts it was opened on are
/// gone. ([commitment] is the row it was opened on.)
class PivaPaymentsScreen extends ConsumerWidget {
  const PivaPaymentsScreen({super.key, required this.commitment});

  final PivaCommitment commitment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final currency = ref.watch(currencyProvider);
    final expenses = ref.watch(installmentTransactionsProvider).value;
    final c =
        ref
            .watch(pivaDeadlinesProvider)
            .where((x) => x.key == commitment.key)
            .firstOrNull ??
        commitment;
    final finance = ref.read(financeServiceProvider);
    String money(double v) => currency.format(v);

    Future<bool> guard(Future<void> Function() write) async {
      try {
        await write();
        return true;
      } catch (e, st) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(
              instrumentToast(
                context,
                l10n.pivaDlSaveError(errorText(context, e, st)),
              ),
            );
        }
        return false;
      }
    }

    Future<void> attach() async {
      final picked = await showChoiceSheet(
        context,
        title: l10n.instAttachPayment,
        emptyLabel: l10n.instNoCandidates,
        options: [
          for (final x in paymentCandidates(expenses ?? const [], c))
            ChoiceOption(
              id: x.id,
              title: reimburseTitle(x),
              subtitle: pivaDay(x.date, locale, year: true),
              amount: '−${plainMoney(currency, x.amount.abs())}',
            ),
        ],
      );
      final id = picked?.id;
      if (id != null) {
        await guard(() => finance.linkTransactionToCommitment(id, c.key));
      }
    }

    Future<void> settle() async {
      final navigator = Navigator.of(context);
      final yes = await showConfirmSheet(
        context,
        title: l10n.pivaDlSettleTitle(money(c.paid)),
        body: l10n.pivaDlSettleBody(money(c.remaining)),
        cancelLabel: l10n.commonCancel,
        confirmLabel: l10n.pivaDlSettleKey,
      );
      if (!yes) return;
      final amounts = settledAmounts(c);
      final done = await guard(
        () => finance.savePivaPayments([
          for (final (i, r) in c.items.indexed)
            savedRow(r, amount: amounts[i], paidDate: null),
        ]),
      );
      if (done) navigator.pop(true);
    }

    return Scaffold(
      backgroundColor: t.body,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Column(
                children: [
                  InstrumentHeader(title: l10n.pivaDlPayments, close: true),
                  InstrumentDisplay(
                    label: c.remaining > 0
                        ? l10n.pivaDlGroupDue
                        : l10n.pivaDlPaid,
                    figure: plainMoney(
                      currency,
                      c.remaining > 0 ? c.remaining : c.amount,
                    ),
                    unit: currency.currencySymbol,
                    figureStyle: StrumentoText.figureBoard,
                    figureGap: 14,
                    titleGap: 12,
                    title: pivaNoBreak(c.label),
                    caption: c.surplus > 0
                        ? l10n.pivaDlSurplus(money(c.surplus))
                        : l10n.pivaDlPaidOf(money(c.paid), money(c.amount)),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.sheet,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(32),
                  ),
                ),
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    kPivaMargin,
                    18,
                    kPivaMargin,
                    24 + MediaQuery.viewPaddingOf(context).bottom,
                  ),
                  children: [
                    if (c.payments.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          l10n.pivaDlNoPayments,
                          style: StrumentoText.detail.copyWith(color: t.soft),
                        ),
                      ),
                    for (final x in c.payments)
                      _PaymentRow(
                        payment: x,
                        day: pivaDay(x.date, locale, year: true),
                        amount: '−${plainMoney(currency, x.amount.abs())}',
                        onUnlink: () => guard(
                          () => finance.linkTransactionToCommitment(x.id, null),
                        ),
                      ),
                    const SizedBox(height: 14),
                    BarButton(
                      key: PivaPaymentsKeys.attach,
                      label: l10n.instAttachPayment,
                      wide: true,
                      onPressed: expenses == null ? null : attach,
                    ),
                    if (c.paid > 0 && c.remaining > 0) ...[
                      const SizedBox(height: 8),
                      BarButton(
                        key: PivaPaymentsKeys.settle,
                        label: l10n.pivaDlSettleKey,
                        tone: BarButtonTone.secondary,
                        onSheet: true,
                        wide: true,
                        onPressed: settle,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({
    required this.payment,
    required this.day,
    required this.amount,
    required this.onUnlink,
  });

  final Transaction payment;
  final String day, amount;
  final VoidCallback onUnlink;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: t.soft.withValues(alpha: 0.2)),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reimburseTitle(payment),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: pivaRowTitle(t),
                  ),
                  Text(day, style: pivaRowSub(t)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(amount, style: pivaRowTitle(t)),
            Semantics(
              button: true,
              label: context.l10n.txUnlink,
              onTap: onUnlink,
              excludeSemantics: true,
              child: Pressable(
                key: PivaPaymentsKeys.unlink(payment.id),
                onPressed: onUnlink,
                pressedScale: 0.9,
                builder: (context, pressed) => SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(Icons.link_off, size: 18, color: t.soft),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
