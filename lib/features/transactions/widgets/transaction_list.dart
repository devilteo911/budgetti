import 'package:budgetti/core/widgets/instrument/error_state.dart';
import 'package:budgetti/core/widgets/instrument/sheet_skeleton.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/movimenti_rules.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/features/home/scaffold_with_nav_bar.dart';
import 'package:budgetti/features/transactions/transaction_detail_screen.dart';
import 'package:budgetti/features/transactions/widgets/day_label.dart';
import 'package:budgetti/features/transactions/widgets/transaction_ledger_item.dart';
import 'package:budgetti/models/period.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The white sheet of Movimenti and what it holds: the movements by day (by
/// month while a search is on or the period is wider than a month), the empty
/// period, or the shape of what is arriving. [header] is the head above the sheet. [now] pins "today" for a test; the clock when null.
class TransactionList extends ConsumerWidget {
  const TransactionList({
    super.key,
    required this.transactions,
    required this.paginatedState,
    required this.scrollController,
    required this.selectedIds,
    required this.onToggleSelection,
    required this.onAdd,
    required this.header,
    this.now,
  });

  final List<Transaction> transactions;
  final PaginatedTransactionsState paginatedState;
  final ScrollController scrollController;
  final Set<String> selectedIds;
  final void Function(String) onToggleSelection;
  final VoidCallback onAdd;
  final Widget header;
  final DateTime? now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = StrumentoTokens.of(context);
    final today = now ?? DateTime.now();
    final query = (ref.watch(transactionSearchProvider) ?? '').trim();
    final range = ref.watch(transactionFiltersProvider).dateRange;
    final byMonth =
        query.isNotEmpty ||
        range == null ||
        monthOf((start: range.start, end: range.end), today) == null;
    final currency = ref.watch(currencyProvider);
    final clearance = DockMetrics.clearance(context);
    final selecting = selectedIds.isNotEmpty;

    final Widget body;
    if (paginatedState.isLoading && transactions.isEmpty) {
      body = const SliverFillRemaining(
        hasScrollBody: false,
        child: SheetSkeleton(),
      );
    } else if (paginatedState.error != null && transactions.isEmpty) {
      body = SliverFillRemaining(
        hasScrollBody: false,
        child: Padding(
          padding: const EdgeInsets.all(kLedgerInset),
          // the notifier keeps the text of the fault, not the fault: said as
          // a plain one, with what is safe and the way to try again
          child: ErrorState(
            error: paginatedState.error!,
            compact: true,
            onRetry: () => ref.invalidate(paginatedTransactionsProvider),
          ),
        ),
      );
    } else if (transactions.isEmpty) {
      body = SliverFillRemaining(
        hasScrollBody: false,
        child: _Empty(searching: query.isNotEmpty, onAdd: onAdd),
      );
    } else {
      final groups = byMonth
          ? monthGroups(transactions)
          : dayGroups(transactions);
      body = SliverMainAxisGroup(
        slivers: [
          for (final g in groups) ...[
            SliverToBoxAdapter(
              child: _GroupHeader(
                text: byMonth
                    ? monthHeading(context, g.day, today)
                    : dayHeading(context, g.day, today),
                net: byMonth ? null : plainMoney(currency, g.net.abs()),
                negative: g.net < 0,
                positive: g.net > 0,
              ),
            ),
            SliverList.builder(
              itemCount: g.rows.length,
              itemBuilder: (context, i) {
                final txn = g.rows[i];
                return TransactionLedgerItem(
                  key: ValueKey(txn.id),
                  transaction: txn,
                  isSelected: selectedIds.contains(txn.id),
                  showDate: byMonth,
                  now: today,
                  onLongPress: () => onToggleSelection(txn.id),
                  onTap: () {
                    if (selecting) {
                      onToggleSelection(txn.id);
                    } else {
                      // Over the bottom bar: the page has a foot of its own.
                      Navigator.of(context, rootNavigator: true).push(
                        MaterialPageRoute(
                          builder: (_) => TransactionDetailScreen(
                            transactions: transactions,
                            initialIndex: transactions.indexOf(txn),
                          ),
                        ),
                      );
                    }
                  },
                );
              },
            ),
          ],
          if (paginatedState.hasMore)
            SliverToBoxAdapter(
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      );
    }

    return CustomScrollView(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        // The sheet is the scaffold's surface; the head and the rounded cap are
        // the grey body laid over it, in one box (two boxes meeting at a
        // fractional pixel leave a hairline), and the cap's white runs a pixel
        // past the body so the edge of the one never shows under the other.
        SliverToBoxAdapter(
          child: ColoredBox(
            color: t.body,
            child: Column(
              children: [
                header,
                SizedBox(
                  height: 14,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        bottom: -1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: t.sheet,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(30),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        body,
        // what is left of the screen under the last row is still the sheet, and
        // the bar has room to sit on it
        SliverFillRemaining(
          hasScrollBody: false,
          fillOverscroll: true,
          child: SizedBox(height: clearance, width: double.infinity),
        ),
      ],
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.text,
    required this.net,
    required this.negative,
    required this.positive,
  });

  final String text;

  /// The day's net, plain; null where the group says no sum (a month).
  final String? net;
  final bool negative;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final sign = negative
        ? '−'
        : positive
        ? '+'
        : '';
    // a whole number of pixels, so the hairlines of the rows below stay crisp
    return SizedBox(
      height: 38,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(kLedgerInset, 16, kLedgerInset, 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                text,
                style: StrumentoText.detail.copyWith(
                  color: t.ink,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
            ),
            if (net != null)
              Text(
                '$sign${net!}',
                style: StrumentoText.detail.copyWith(
                  color: t.soft,
                  height: 1.2,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.searching, required this.onAdd});

  final bool searching;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(kLedgerInset, 50, kLedgerInset, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            searching ? l10n.txNoResults : l10n.movEmptyTitle,
            textAlign: TextAlign.center,
            style: StrumentoText.section.copyWith(color: t.ink),
          ),
          const SizedBox(height: 10),
          Text(
            searching ? l10n.txNoResultsHint : l10n.movEmptyBody,
            textAlign: TextAlign.center,
            style: StrumentoText.detail.copyWith(color: t.soft),
          ),
          if (!searching) ...[
            const SizedBox(height: 28),
            BarButton(label: l10n.movEmptyAction, wide: true, onPressed: onAdd),
          ],
        ],
      ),
    );
  }
}
