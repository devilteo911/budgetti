import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/plan_rules.dart' show euphonicA;
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/core/widgets/skeleton.dart';
import 'package:budgetti/features/transactions/widgets/day_label.dart';
import 'package:budgetti/features/transactions/widgets/month_ruler.dart';
import 'package:budgetti/models/period.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// The head of Movimenti, as its board draws it: the title with the filter key,
/// the account, the search, the month ruler (or the chips of the active
/// filters), and the net of what is listed with a line that says what it is.
/// [now] pins "today" for a test; the clock when null.
class MovimentiHeader extends ConsumerStatefulWidget {
  const MovimentiHeader({
    super.key,
    this.now,
    required this.onFilter,
    required this.onAccount,
  });

  final DateTime? now;
  final VoidCallback onFilter;
  final VoidCallback onAccount;

  static const margin = 26.0;

  /// The search field and its clear key, so tests can reach them.
  static const searchKey = Key('movimenti-search');
  static const clearKey = Key('movimenti-search-clear');
  static const filterKey = Key('movimenti-filter');

  @override
  ConsumerState<MovimentiHeader> createState() => _MovimentiHeaderState();
}

class _MovimentiHeaderState extends ConsumerState<MovimentiHeader> {
  late final _controller = TextEditingController(
    text: ref.read(transactionSearchProvider),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setSearch(String q) =>
      ref.read(transactionSearchProvider.notifier).set(q);

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final now = widget.now ?? DateTime.now();
    final locale = Localizations.localeOf(context).toString();
    final currency = ref.watch(currencyProvider);
    final filters = ref.watch(transactionFiltersProvider);
    final notifier = ref.read(transactionFiltersProvider.notifier);
    final query = (ref.watch(transactionSearchProvider) ?? '').trim();
    // Back clears the search from outside the field: the text goes with it
    ref.listen(transactionSearchProvider, (_, next) {
      if ((next ?? '').isEmpty && _controller.text.isNotEmpty) {
        _controller.clear();
      }
    });
    final totals = ref.watch(filteredTotalsProvider);
    final walletId = ref.watch(selectedWalletIdProvider);
    final accounts = ref.watch(accountsProvider).value ?? const [];
    final wallet = accounts.where((a) => a.id == walletId).firstOrNull;

    final range = filters.dateRange;
    final month = range == null
        ? null
        : monthOf((start: range.start, end: range.end), now);
    String monthName(DateTime m) =>
        (m.year == now.year
                ? DateFormat.MMMM(locale)
                : DateFormat.yMMMM(locale))
            .format(m);

    final narrowed = filters.categories.isNotEmpty || filters.tags.isNotEmpty;
    // Not a whole month: a preset, a picked stretch, all time. Or a category or
    // a tag. The key says so, and the chips take the ruler's place.
    final filtering = narrowed || month == null;
    String periodChip() => range == null
        ? l10n.txAllTime
        : month != null
        ? monthHeading(context, month, now)
        : rangeLabel(locale, range.start, range.end);
    void backToThisMonth() {
      final r = defaultFilterRange(now);
      notifier.setDateRange(DateTimeRange(start: r.start, end: r.end));
    }

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          MovimentiHeader.margin,
          16,
          MovimentiHeader.margin,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The title, its key and the account sit on one explicit grid: the
            // key and the account are 48 high where the board draws them
            // smaller, so they overlap the title's box instead of pushing the
            // search down.
            SizedBox(
              height: 76.5,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    child: Text(
                      l10n.txMovements,
                      style: StrumentoText.title.copyWith(
                        color: t.ink,
                        height: 1.2,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    top: 8.5,
                    child: RoundKey(
                      key: MovimentiHeader.filterKey,
                      icon: Icons.filter_list,
                      label: l10n.txFilters,
                      lamp: filtering,
                      onPressed: widget.onFilter,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 27,
                    child: Semantics(
                      button: true,
                      child: InkWell(
                        onTap: accounts.isEmpty ? null : widget.onAccount,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: 48,
                            maxWidth: 240,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  wallet?.name ?? l10n.txAllWallets,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: StrumentoText.detail.copyWith(
                                    color: t.soft,
                                  ),
                                ),
                              ),
                              if (accounts.isNotEmpty)
                                Icon(
                                  Icons.keyboard_arrow_down,
                                  size: 16,
                                  color: t.soft,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _SearchField(controller: _controller, onChanged: _setSearch),
            if (filtering)
              _Chips(
                labels: [
                  for (final c in filters.categories)
                    (label: c, onRemove: () => notifier.toggleCategory(c)),
                  for (final tag in filters.tags)
                    (label: '#$tag', onRemove: () => notifier.toggleTag(tag)),
                  (
                    label: periodChip(),
                    // a period is taken off to "all time", all time to this month
                    onRemove: range == null
                        ? backToThisMonth
                        : () => notifier.setDateRange(null),
                  ),
                ],
              )
            else
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: MonthRuler(
                  months: rulerMonths(month, now),
                  selected: month,
                  onSelect: (m) {
                    final r = monthRange(m, now);
                    notifier.setDateRange(
                      DateTimeRange(start: r.start, end: r.end),
                    );
                  },
                  onStep: (d) {
                    final r = monthRange(stepMonth(month, d, now), now);
                    notifier.setDateRange(
                      DateTimeRange(start: r.start, end: r.end),
                    );
                  },
                ),
              ),
            const SizedBox(height: 11),
            if (!totals.hasValue)
              const _FigureSkeleton()
            else
              _Net(
                totals: totals.requireValue,
                currency: currency,
                caption: _caption(
                  context,
                  totals.requireValue,
                  currency,
                  query,
                  month == null ? null : monthName(month),
                ),
              ),
            const SizedBox(height: 22),
          ],
        ),
      ),
    );
  }

  /// The line under the figure: what the net is of, or how many were found.
  String _caption(
    BuildContext context,
    FilteredTotals totals,
    NumberFormat currency,
    String query,
    String? month,
  ) {
    final l10n = context.l10n;
    if (query.isNotEmpty) {
      return totals.expenseCount == 0
          ? l10n.movFound(totals.count)
          : l10n.movFoundAverage(
              totals.count,
              currency.format(totals.averageSpend),
            );
    }
    if (totals.count == 0) {
      return month == null
          ? l10n.txNoTransactionsPeriod
          : euphonicA(l10n.movNoneIn(month));
    }
    final income = bareMoney(currency, totals.income);
    final expense = bareMoney(currency, totals.expense);
    return month == null
        ? l10n.movNetPeriod(income, expense)
        : l10n.movNetOf(month, income, expense);
  }
}

class _Net extends StatelessWidget {
  const _Net({
    required this.totals,
    required this.currency,
    required this.caption,
  });

  final FilteredTotals totals;
  final NumberFormat currency;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MoneyFigure(
          currency: currency,
          value: totals.count == 0 ? null : totals.net,
          size: 52,
          signed: true,
        ),
        const SizedBox(height: 1),
        Text(caption, style: StrumentoText.detail.copyWith(color: t.soft)),
      ],
    );
  }
}

class _FigureSkeleton extends StatelessWidget {
  const _FigureSkeleton();

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final bar = Color.alphaBlend(t.ink.withValues(alpha: 0.09), t.body);
    return ShimmerLoading(
      baseColor: bar,
      highlightColor: Color.alphaBlend(t.ink.withValues(alpha: 0.05), t.body),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Skeleton(height: 40, width: 190, borderRadius: 14, color: bar),
          const SizedBox(height: 18),
          Skeleton(height: 10, width: 260, borderRadius: 5, color: bar),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.tile,
        borderRadius: BorderRadius.circular(14),
      ),
      child: SizedBox(
        height: 40,
        child: Row(
          children: [
            const SizedBox(width: 14),
            Icon(Icons.search, size: 18, color: t.soft),
            const SizedBox(width: 11),
            Expanded(
              child: TextField(
                key: MovimentiHeader.searchKey,
                controller: controller,
                onChanged: onChanged,
                textInputAction: TextInputAction.search,
                cursorColor: t.ink,
                style: StrumentoText.value.copyWith(
                  color: t.ink,
                  fontWeight: FontWeight.w400,
                ),
                decoration: InputDecoration(
                  isCollapsed: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: l10n.txSearch,
                  hintStyle: StrumentoText.value.copyWith(
                    color: t.soft,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ),
            ValueListenableBuilder(
              valueListenable: controller,
              builder: (context, value, _) => value.text.isEmpty
                  ? const SizedBox(width: 14)
                  : Semantics(
                      button: true,
                      label: l10n.txSearchClear,
                      excludeSemantics: true,
                      child: InkResponse(
                        key: MovimentiHeader.clearKey,
                        radius: 24,
                        onTap: () {
                          controller.clear();
                          onChanged('');
                        },
                        child: SizedBox(
                          width: 48,
                          height: 40,
                          child: Center(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: t.soft,
                                shape: BoxShape.circle,
                              ),
                              child: SizedBox.square(
                                dimension: 18,
                                child: Icon(
                                  Icons.close,
                                  size: 12,
                                  color: t.tile,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The active filters as dark pills, each taken off with a tap.
class _Chips extends StatelessWidget {
  const _Chips({required this.labels});

  final List<({String label, VoidCallback onRemove})> labels;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: SizedBox(
        height: 48,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final c in labels)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Semantics(
                    button: true,
                    label: c.label,
                    excludeSemantics: true,
                    onTap: c.onRemove,
                    child: GestureDetector(
                      onTap: c.onRemove,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: t.inverseFace,
                          borderRadius: BorderRadius.circular(17),
                        ),
                        child: SizedBox(
                          height: 34,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 13),
                            child: Row(
                              children: [
                                Text(
                                  c.label,
                                  style: StrumentoText.label.copyWith(
                                    color: t.inverseText,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Icon(
                                  Icons.close,
                                  size: 12,
                                  color: t.inverseText,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
