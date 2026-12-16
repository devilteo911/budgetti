import 'package:budgetti/core/budget_rules.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/plan_rules.dart' show ratesSummary;
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/app_sheet.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/error_state.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/pace_ruler.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/core/widgets/instrument/sheet_skeleton.dart';
import 'package:budgetti/features/budget/set_budget_modal.dart';
import 'package:budgetti/features/budget/widgets/budget_disc.dart';
import 'package:budgetti/models/budget.dart';
import 'package:budgetti/models/category.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// The keys of the screen, for the tests.
class BudgetKeys {
  BudgetKeys._();

  /// The header's key that turns the order of the rows.
  static const sort = Key('budget-sort');

  /// The row to the installment plans.
  static const installments = Key('budget-installments');
  static Key row(String category) => ValueKey('budget-row-$category');

  /// A category with no limit yet: touching it asks for one.
  static Key untracked(String category) =>
      ValueKey('budget-untracked-$category');
}

/// *Budget* (`KitRate.png`): this month's use of all the limits as a display
/// (the percentage, **never clamped**: over 100% the lamp is lit and the words
/// say so), a link to the installment plans and, on the white sheet, the
/// categories that have a limit, the most used first. A row opens its *Limite*
/// sheet. Every number is a rule in `budget_rules.dart` (over [budgetPace], the
/// ratio the Home's lamp reads); this file draws them. [now] is today, for the
/// tests.
class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key, this.now});

  final DateTime? now;

  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  BudgetOrder _order = BudgetOrder.used;

  DateTime get _today => widget.now ?? DateTime.now();

  Future<void> _openLimit(String category, double limit) => showAppSheet<void>(
    context,
    isScrollControlled: true,
    enableDrag: false,
    builder: (_) => SetBudgetModal(
      categoryName: category,
      currentLimit: limit,
      now: widget.now,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final currency = ref.watch(currencyProvider);
    final today = _today;

    final categoriesAsync = ref.watch(categoriesProvider);
    final budgetsAsync = ref.watch(budgetsProvider);
    final statsAsync = ref.watch(budgetStatsProvider);
    final plans = ref.watch(installmentsProvider).value ?? const [];
    final icons = ref.watch(categoryIconCacheProvider);

    final failed = [
      categoriesAsync,
      budgetsAsync,
      statsAsync,
    ].where((a) => a.hasError && !a.hasValue).firstOrNull;
    final ready =
        categoriesAsync.hasValue &&
        budgetsAsync.hasValue &&
        statsAsync.hasValue;
    final budgets = budgetsAsync.value ?? const <Budget>[];
    final spending = statsAsync.value ?? const <String, double>{};

    final expense = [
      for (final c in categoriesAsync.value ?? const <Category>[])
        if (c.type == 'expense') c.name,
    ];
    final limits = {for (final b in budgets) b.category: b.limit};
    final totals = budgetTotals(budgets, spending);
    final reading = budgetReading(totals.spent, totals.limit, today);
    final lines = budgetLines(
      categories: expense,
      limits: limits,
      spending: spending,
      today: today,
      order: _order,
    );
    final untracked = untrackedCategories(expense, limits);
    final rates = ratesSummary(plans, today);

    return Scaffold(
      backgroundColor: t.body,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: InstrumentHeader(
                title: l10n.budgetScreenTitle,
                trailing: RoundKey(
                  key: BudgetKeys.sort,
                  icon: Icons.swap_vert,
                  // the label says what the key does: the other order
                  label: _order == BudgetOrder.used
                      ? l10n.budgetSortByName
                      : l10n.budgetSortByUse,
                  size: 36,
                  tone: RoundKeyTone.light,
                  onPressed: () => setState(() => _order = _order.other),
                ),
              ),
            ),
            Padding(
              // 10 under the display: the board's (Rate's is 12)
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: _Display(
                reading: ready && reading.set ? reading : null,
                currency: currency,
                today: today,
                month: DateFormat('MMMM', locale).format(today),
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
                child: failed != null
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: ErrorState(
                          error: failed.error!,
                          compact: true,
                          onRetry: () => ref
                            ..invalidate(categoriesProvider)
                            ..invalidate(budgetsProvider),
                        ),
                      )
                    : !ready
                    ? const SheetSkeleton()
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
                        children: [
                          _InstallmentsRow(
                            monthly: rates.monthly,
                            running: rates.active.isNotEmpty,
                            byHand: rates.byHand,
                            currency: currency,
                          ),
                          if (expense.isEmpty)
                            _Empty(
                              title: l10n.budgetNoCategories,
                              hint: l10n.budgetEmptyHint,
                            )
                          else ...[
                            if (lines.isEmpty)
                              _Empty(
                                title: l10n.budgetNoLimits,
                                hint: l10n.budgetNoLimitsHint,
                              )
                            else ...[
                              _SectionLabel(
                                label: l10n.budgetTracked,
                                count: lines.length,
                              ),
                              for (final line in lines)
                                _LineRow(
                                  key: BudgetKeys.row(line.category),
                                  line: line,
                                  icon:
                                      icons[line.category] ??
                                      Icons.label_outline,
                                  currency: currency,
                                  onOpen: () =>
                                      _openLimit(line.category, line.limit),
                                ),
                            ],
                            if (untracked.isNotEmpty) ...[
                              _SectionLabel(
                                label: l10n.budgetUntracked,
                                count: untracked.length,
                              ),
                              for (final category in untracked)
                                _UntrackedRow(
                                  key: BudgetKeys.untracked(category),
                                  category: category,
                                  spent: spending[category] ?? 0,
                                  icon: icons[category] ?? Icons.label_outline,
                                  currency: currency,
                                  onOpen: () => _openLimit(category, 0),
                                ),
                            ],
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

/// The display: the use of the month as a percentage, what is left (or what is
/// over), the figures, the month on its ruler and a sentence about the pace.
/// No [reading] is a display with no data (dashes, never a zero).
class _Display extends StatelessWidget {
  const _Display({
    required this.reading,
    required this.currency,
    required this.today,
    required this.month,
  });

  final BudgetReading? reading;
  final NumberFormat currency;
  final DateTime today;
  final String month;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final r = reading;
    return InstrumentDisplay(
      label: l10n.budgetUsage(month),
      figure: r == null ? null : '${r.percent}',
      unit: '%',
      // the board tracks its digits tighter than the kit's 62
      figureStyle: StrumentoText.figure.copyWith(letterSpacing: -6),
      // measured on the board: this figure sits lower than the 72 one of Rate
      figureGap: 19,
      titleGap: 7,
      lamp: r?.lit ?? false,
      title: r == null
          ? null
          : r.over
          ? l10n.homeBudgetOver(wholeMoney(currency, r.amount))
          : l10n.homeBudgetFree(wholeMoney(currency, r.amount)),
      footer: r == null
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 1),
                Text(
                  l10n.budgetSpentOf(
                    bareMoney(currency, r.pace.spent),
                    wholeMoney(currency, r.pace.limit),
                  ),
                  style: StrumentoText.detail.copyWith(color: t.ink),
                ),
                const SizedBox(height: 9),
                PaceRuler(
                  pace: r.pace,
                  today: today,
                  todayLabel: l10n.homeToday,
                ),
                const SizedBox(height: 8),
                Text(switch (r.note) {
                  BudgetNote.ahead => l10n.budgetPaceAhead(
                    wholeMoney(currency, r.aheadEuros.toDouble()),
                  ),
                  BudgetNote.under => l10n.budgetPaceUnder,
                  BudgetNote.overDaysLeft => l10n.budgetOverDaysLeft(
                    r.daysLeft,
                  ),
                  BudgetNote.overLastDay => l10n.budgetOverLastDay,
                  BudgetNote.none => '',
                }, style: StrumentoText.detail.copyWith(color: t.soft)),
              ],
            ),
    );
  }
}

/// The way to the installment plans: what they cost a month, or the way to add one.
class _InstallmentsRow extends StatelessWidget {
  const _InstallmentsRow({
    required this.monthly,
    required this.running,
    required this.byHand,
    required this.currency,
  });

  final double monthly;

  /// A plan scheduled by hand is among them: [monthly] is then the next rates.
  final bool byHand;
  final bool running;
  final NumberFormat currency;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final sub = !running
        ? l10n.instAddPlan
        : byHand
        ? l10n.instNextRates(currency.format(monthly))
        : l10n.dashPerMonth(currency.format(monthly));
    return Semantics(
      button: true,
      label: '${l10n.budgetInstallments}, $sub',
      excludeSemantics: true,
      onTap: () => context.push('/installments'),
      child: Pressable(
        key: BudgetKeys.installments,
        onPressed: () => context.push('/installments'),
        pressedScale: 0.99,
        builder: (context, pressed) => DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: t.soft.withValues(alpha: 0.2)),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Row(
              children: [
                const BudgetDisc(icon: Icons.pie_chart_outline),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.budgetInstallments,
                        style: StrumentoText.text.copyWith(color: t.ink),
                      ),
                      Text(
                        sub,
                        style: StrumentoText.label.copyWith(color: t.soft),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, size: 18, color: t.ink),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final soft = StrumentoText.label.copyWith(
      color: StrumentoTokens.of(context).soft,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 1),
      child: Row(
        children: [
          Expanded(child: Text(label, style: soft)),
          Text('$count', style: soft),
        ],
      ),
    );
  }
}

/// A category with a limit: its icon, its name, what is spent of the limit, the
/// percentage (in the lamp's orange once over) and a bar (dark, orange once over,
/// on a pale track). Touching it opens its *Limite*.
class _LineRow extends StatelessWidget {
  const _LineRow({
    super.key,
    required this.line,
    required this.icon,
    required this.currency,
    required this.onOpen,
  });

  final BudgetLine line;
  final IconData icon;
  final NumberFormat currency;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final of = context.l10n.budgetSpentOf(
      bareMoney(currency, line.spent),
      bareMoney(currency, line.limit),
    );
    final percent = '${line.percent}%';
    // the board draws these at 12.5, a half step under the label
    final small = StrumentoText.label.copyWith(fontSize: 12.5);
    return Semantics(
      button: true,
      label: '${line.category}, $of, $percent',
      excludeSemantics: true,
      onTap: onOpen,
      child: Pressable(
        onPressed: onOpen,
        pressedScale: 0.99,
        builder: (context, pressed) => SizedBox(
          height: 56,
          child: Row(
            children: [
              BudgetDisc(icon: icon),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            line.category,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: StrumentoText.text.copyWith(color: t.ink),
                          ),
                        ),
                        Text(of, style: small.copyWith(color: t.soft)),
                        const SizedBox(width: 13),
                        // a column of its own: the amounts end on one line
                        ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 34),
                          child: Text(
                            percent,
                            textAlign: TextAlign.right,
                            style: small.copyWith(
                              fontWeight: FontWeight.w700,
                              color: line.over ? t.lampText : t.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    _Bar(fill: line.fill, over: line.over),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The row's bar: [fill] of the track in the ink, in the lamp's orange once [over].
class _Bar extends StatelessWidget {
  const _Bar({required this.fill, required this.over});

  final double fill;
  final bool over;

  static const _thick = 5.0;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final radius = BorderRadius.circular(_thick / 2);
    return ExcludeSemantics(
      child: SizedBox(
        height: _thick,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: t.soft.withValues(alpha: 0.15),
            borderRadius: radius,
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: fill,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: over ? t.lamp : t.ink,
                borderRadius: radius,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A category with no limit: its icon, its name and what is spent on it this
/// month (nothing drawn at zero). Touching it opens its *Limite*, empty.
class _UntrackedRow extends StatelessWidget {
  const _UntrackedRow({
    super.key,
    required this.category,
    required this.spent,
    required this.icon,
    required this.currency,
    required this.onOpen,
  });

  final String category;
  final double spent;
  final IconData icon;
  final NumberFormat currency;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final amount = spent > 0 ? bareMoney(currency, spent) : '';
    return Semantics(
      button: true,
      label: amount.isEmpty ? category : '$category, $amount',
      excludeSemantics: true,
      onTap: onOpen,
      child: Pressable(
        onPressed: onOpen,
        pressedScale: 0.99,
        builder: (context, pressed) => SizedBox(
          height: 56,
          child: Row(
            children: [
              BudgetDisc(icon: icon),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: StrumentoText.text.copyWith(color: t.ink),
                ),
              ),
              Text(
                amount,
                style: StrumentoText.label.copyWith(
                  fontSize: 12.5,
                  color: t.soft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nothing to track yet: what a limit is for (the list under it is the way to
/// give one).
class _Empty extends StatelessWidget {
  const _Empty({required this.title, required this.hint});

  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 36, 0, 24),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: StrumentoText.section.copyWith(color: t.ink),
          ),
          const SizedBox(height: 10),
          Text(
            hint,
            textAlign: TextAlign.center,
            style: StrumentoText.detail.copyWith(color: t.soft),
          ),
        ],
      ),
    );
  }
}
