import 'package:budgetti/core/detail_rules.dart' show rataTicks;
import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/plan_rules.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/confirm_sheet.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/error_state.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/core/widgets/instrument/sheet_skeleton.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/features/installments/plan_screen.dart';
import 'package:budgetti/features/installments/plan_text.dart';
import 'package:budgetti/features/transactions/widgets/detail_parts.dart'
    show RataTicksBar;
import 'package:budgetti/models/installment.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// The keys of the screen, for the tests that follow a tap to the service.
class InstallmentKeys {
  InstallmentKeys._();

  /// The + of the header, and the button of the empty screen.
  static const add = Key('installments-add');
  static const addEmpty = Key('installments-add-empty');
  static Key row(String id) => ValueKey('installment-row-$id');
}

/// *Rate*: what is still to pay on the plans that run, and a row for each plan,
/// the running ones first and the settled ones after. "Running" is derived from
/// today's date, so a plan retires itself the month its last rate falls due.
/// No lamp: a rate with no movement tied to it is a thing to link, not a
/// decision (its tick is an outline).
class InstallmentsScreen extends ConsumerWidget {
  const InstallmentsScreen({super.key, this.now});

  /// Today, for the tests; the clock otherwise.
  final DateTime? now;

  void _open(BuildContext context, {Installment? existing}) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PlanScreen(existing: existing, now: now),
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final currency = ref.watch(currencyProvider);
    final plansAsync = ref.watch(installmentsProvider);
    final today = now ?? DateTime.now();
    // Real charges attached to each plan, so a row can show what the schedule
    // says *and* what the ledger confirms.
    final txns = ref.watch(installmentTransactionsProvider).value ?? const [];
    final linkedCounts = <String, int>{};
    for (final x in txns) {
      final id = x.installmentId;
      if (id != null) linkedCounts[id] = (linkedCounts[id] ?? 0) + 1;
    }

    final plans = plansAsync.value;
    final (:active, :settled, :owed, :monthly, :byHand) = ratesSummary(
      plans ?? const [],
      today,
    );

    Widget section(String label, List<Installment> list) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: StrumentoText.label.copyWith(color: t.soft),
                ),
              ),
              Text(
                '${list.length}',
                style: StrumentoText.label.copyWith(color: t.soft),
              ),
            ],
          ),
        ),
        for (final p in list)
          _PlanRow(
            key: InstallmentKeys.row(p.id),
            plan: p,
            now: today,
            currency: currency,
            linked: linkedCounts[p.id] ?? 0,
            onOpen: () => _open(context, existing: p),
          ),
      ],
    );

    return Scaffold(
      backgroundColor: t.body,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: InstrumentHeader(
                title: l10n.instScreenTitle,
                trailing: RoundKey(
                  key: InstallmentKeys.add,
                  icon: Icons.add,
                  label: l10n.instAddPlan,
                  size: 36,
                  tone: RoundKeyTone.light,
                  onPressed: () => _open(context),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: InstrumentDisplay(
                label: l10n.instStillOwed,
                // dashes while the plans load, not a false zero
                figure: plans == null ? null : plainMoney(currency, owed),
                unit: currency.currencySymbol,
                figureStyle: StrumentoText.figureHero,
                caption: plans == null || plans.isEmpty
                    ? null
                    : (byHand ? l10n.instNextActive : l10n.instMonthlyActive)(
                        currency.format(monthly),
                        active.length,
                      ),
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
                child: plans == null
                    ? plansAsync.hasError
                          ? Padding(
                              padding: const EdgeInsets.all(24),
                              child: ErrorState(
                                error: plansAsync.error!,
                                compact: true,
                                onRetry: () =>
                                    ref.invalidate(installmentsProvider),
                              ),
                            )
                          : const SheetSkeleton()
                    : plans.isEmpty
                    ? _Empty(onAdd: () => _open(context))
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                        children: [
                          if (active.isNotEmpty)
                            section(l10n.instActive, active),
                          if (settled.isNotEmpty)
                            section(l10n.instSettled, settled),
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

/// One plan: its name and what a rate is, a tick a rate, what is paid and tied
/// to a movement, and what is left. A swipe to the left deletes it (asking first).
class _PlanRow extends ConsumerWidget {
  const _PlanRow({
    super.key,
    required this.plan,
    required this.now,
    required this.currency,
    required this.linked,
    required this.onOpen,
  });

  final Installment plan;
  final DateTime now;
  final NumberFormat currency;
  final int linked;
  final VoidCallback onOpen;

  Future<bool> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final finance = ref.read(financeServiceProvider);
    final yes = await showConfirmSheet(
      context,
      title: l10n.instDeletePlanTitle,
      body: l10n.instDeletePlanBody(plan.description),
      cancelLabel: l10n.commonCancel,
      confirmLabel: l10n.commonDelete,
    );
    if (!yes) return false;
    try {
      await finance.deleteInstallment(plan.id);
      return true;
    } catch (e, st) {
      if (context.mounted) {
        messenger.showSnackBar(
          instrumentToast(context, l10n.txError(errorText(context, e, st))),
        );
      }
      return false;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final paid = plan.paidCount(now);
    final next = plan.nextDueDate(now);
    final settled = next == null;
    final rate = plainMoney(currency, plan.nextAmount(now));
    final name = StrumentoText.value.copyWith(
      fontWeight: FontWeight.w600,
      color: t.ink,
    );
    final small = StrumentoText.label.copyWith(color: t.soft);

    return Dismissible(
      key: ValueKey('dismiss-${plan.id}'),
      direction: DismissDirection.endToStart,
      background: ColoredBox(
        color: t.tile,
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Icon(Icons.delete_outline, color: t.ink),
          ),
        ),
      ),
      confirmDismiss: (_) => _confirmDelete(context, ref),
      child: Semantics(
        button: true,
        onTap: onOpen,
        // the swipe has no visible control: a screen reader gets it as an action
        customSemanticsActions: {
          CustomSemanticsAction(label: l10n.commonDelete): () =>
              _confirmDelete(context, ref),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onOpen,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: t.sheet,
              border: Border(
                bottom: BorderSide(color: t.soft.withValues(alpha: 0.2)),
              ),
            ),
            // a settled plan is a ledger entry: faded, not an alarm
            child: Opacity(
              opacity: settled ? 0.5 : 1,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            plan.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: name,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          settled
                              ? (plan.isCustom
                                    ? l10n.instRateCount(plan.installmentCount)
                                    : l10n.instPerMo(rate))
                              : l10n.instNextRate(
                                  rate,
                                  DateFormat('d MMM', locale).format(next),
                                  elidesArticle(next.day) ? 'yes' : 'no',
                                ),
                          style: small,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    RataTicksBar(
                      key: ValueKey('ticks-${plan.id}'),
                      height: 20,
                      ticks: rataTicks(
                        count: plan.paymentCount,
                        paid: plan.duePayments(now),
                        linked: linked,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            withDown(
                              l10n,
                              plan,
                              l10n.instPaidLinked(
                                paid,
                                plan.installmentCount,
                                linked,
                              ),
                            ),
                            style: small,
                          ),
                        ),
                        Text(
                          settled
                              ? l10n.instSettledLabel
                              : l10n.instRemaining(
                                  plainMoney(
                                    currency,
                                    plan.remainingAmount(now),
                                  ),
                                ),
                          style: small,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// No plan at all: what a plan is for, and the way to add one.
class _Empty extends StatelessWidget {
  const _Empty({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 50, 24, 24),
      child: Column(
        children: [
          Text(
            l10n.instNoPlans,
            textAlign: TextAlign.center,
            style: StrumentoText.section.copyWith(color: t.ink),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.instEmptyHint,
            textAlign: TextAlign.center,
            style: StrumentoText.detail.copyWith(color: t.soft),
          ),
          const SizedBox(height: 28),
          BarButton(
            key: InstallmentKeys.addEmpty,
            label: l10n.instAddPlan,
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }
}
