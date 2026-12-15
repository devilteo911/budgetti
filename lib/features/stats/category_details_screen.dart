import 'package:budgetti/core/widgets/instrument/error_state.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/stats_rules.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/features/stats/widgets/stats_charts.dart';
import 'package:budgetti/features/stats/widgets/stats_parts.dart';
import 'package:budgetti/features/transactions/widgets/day_label.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// The keys of the page, for the tests.
class CategoryKeys {
  CategoryKeys._();

  static const error = Key('category-error');
  static Key row(String id) => ValueKey('category-row-$id');
}

/// One category, as its board draws it: what it came to in the period and its
/// share of everything spent, against its budget when it has one; the mean
/// month, the highest spend and how many; twelve months of bars with their
/// mean; and the transactions that make the period up. The figures are the own
/// share (a shared dinner counts what the owner pays, and says so on its row).
/// [now] pins "today" for a test; the clock when null.
class CategoryDetailsScreen extends ConsumerWidget {
  const CategoryDetailsScreen({super.key, required this.category, this.now});

  final String category;
  final DateTime? now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = StrumentoTokens.of(context);
    final today = now ?? DateTime.now();
    final period = ref.watch(selectedStatsPeriodProvider);
    final accountId = ref.watch(statsAccountProvider);
    final window = categoryWindow(period, today);
    final rows = ref.watch(
      statsRowsProvider((
        start: window.start,
        end: window.end,
        accountId: accountId,
      )),
    );

    return Scaffold(
      backgroundColor: t.body,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            InstrumentHeader(title: category),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.sheet,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(32),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(32),
                  ),
                  child: rows.when(
                    loading: () => const SizedBox.shrink(),
                    error: (e, st) => Padding(
                      padding: const EdgeInsets.all(kStatsMargin),
                      child: ErrorState(
                        key: CategoryKeys.error,
                        error: e,
                        compact: true,
                        onRetry: () => ref.invalidate(statsRowsProvider),
                      ),
                    ),
                    data: (raw) => _page(context, ref, raw, period, today),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _page(
    BuildContext context,
    WidgetRef ref,
    List<Transaction> raw,
    StatsPeriod period,
    DateTime today,
  ) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final currency = ref.watch(currencyProvider);
    final limit = ref.watch(budgetMapProvider)[category]?.limit ?? 0;
    final accounts = ref.watch(accountMapProvider);

    // the own share, once, on the raw rows
    final own = ownView(raw);
    final data = statsForPeriod(own, period);
    final total = data.categoryTotals[category] ?? 0;
    final month = period.month == null
        ? null
        : DateTime(period.year, period.month!);
    // the rows are the raw ones (an expense paid back in full stays, at 0) and
    // each is read at the owner's share
    final ownById = {for (final x in own) x.id: x};
    final mine =
        [
          for (final x in raw)
            if (x.isExpense &&
                x.category == category &&
                period.contains(x.date))
              ownById[x.id] ?? x,
        ]..sort((a, b) {
          final c = b.date.compareTo(a.date);
          return c != 0 ? c : a.id.compareTo(b.id);
        });
    final trend = trendOf(own, category, trendEnd(period, today));
    final avg = trendAverage(trend);
    final highest = mine.fold<double>(
      0,
      (m, x) => x.amount.abs() > m ? x.amount.abs() : m,
    );
    final pct = percentOf(total, data.totalExpenses);

    final monthName = month == null
        ? ''
        : (month.year == today.year
                  ? DateFormat.MMMM(locale)
                  : DateFormat.yMMMM(locale))
              .format(month);
    final budget = month == null ? null : budgetLine(total, limit);

    return ListView(
      padding: EdgeInsets.fromLTRB(
        kStatsMargin,
        22,
        kStatsMargin,
        MediaQuery.viewPaddingOf(context).bottom + 24,
      ),
      children: [
        StatsReading(
          label: month == null
              ? l10n.statsCatYear('${period.year}', pct)
              : l10n.statsCatMonth(monthName, pct),
          figure: bareMoney(currency, total),
          currency: currency,
          figureSize: 54,
        ),
        if (budget != null && budget.state != BudgetState.none) ...[
          const SizedBox(height: 7),
          LampLine(
            lit: budget.state == BudgetState.over,
            text: budget.state == BudgetState.over
                ? l10n.statsBudgetOver(
                    wholeMoney(currency, budget.amount),
                    wholeMoney(currency, limit),
                  )
                : l10n.statsBudgetUnder(
                    wholeMoney(currency, budget.amount),
                    wholeMoney(currency, limit),
                  ),
          ),
        ],
        const SizedBox(height: 13),
        StatTiles(
          tiles: [
            StatTile(
              label: l10n.statsTileAvgMonth,
              value: wholeMoney(currency, avg),
            ),
            StatTile(
              label: l10n.statsTileHighest,
              value: wholeMoney(currency, highest),
            ),
            StatTile(label: l10n.statsTransactions, value: '${mine.length}'),
          ],
        ),
        const SizedBox(height: 18),
        Text(l10n.statsLastTwelve, style: statsSectionStyle(t)),
        const SizedBox(height: 1),
        BarsChart(
          values: [for (final e in trend) e.amount],
          height: 154,
          highlight: 11,
          average: avg,
          averageLabel: l10n.statsAvgChart(bareMoney(currency, avg)),
          letters: [for (final e in trend) monthLetter(e.month, locale)],
        ),
        const SizedBox(height: 16),
        Text(l10n.statsTransactions, style: statsSectionStyle(t)),
        const SizedBox(height: 4),
        if (mine.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.statsNoTransactionsIn(
                month == null ? '${period.year}' : monthName,
              ),
              style: StrumentoText.detail.copyWith(color: t.soft),
            ),
          )
        else
          for (final x in mine)
            _Row(
              key: CategoryKeys.row(x.id),
              txn: x,
              currency: currency,
              line: [
                dayShort(context, x.date, today),
                if (accounts.length > 1 && accounts[x.accountId] != null)
                  accounts[x.accountId]!.name,
                if (x.othersShare > 0) l10n.statsYourShare,
              ].join(', '),
            ),
      ],
    );
  }
}

/// A transaction of the period: what it is, the date and where, and what it cost
/// the owner (a shared expense says "tua parte" and shows the part).
class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.txn,
    required this.currency,
    required this.line,
  });

  final Transaction txn;
  final NumberFormat currency;
  final String line;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: t.soft.withValues(alpha: 0.15)),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    txn.description.isEmpty ? '—' : txn.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: StrumentoText.control.copyWith(
                      color: t.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    line,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: StrumentoText.label.copyWith(
                      color: t.soft,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              // a spend paid back in full is a plain 0,00, never "−0,00"
              '${txn.amount == 0 ? '' : '−'}${plainMoney(currency, txn.amount.abs())}',
              style: StrumentoText.control.copyWith(
                color: t.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
