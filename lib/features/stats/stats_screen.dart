import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/plan_rules.dart' show elidesArticle;
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/stats_rules.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/app_sheet.dart';
import 'package:budgetti/core/widgets/instrument/choice_sheet.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/core/widgets/instrument/segments.dart';
import 'package:budgetti/core/widgets/instrument/tick_ruler.dart';
import 'package:budgetti/core/widgets/skeleton.dart';
import 'package:budgetti/features/home/scaffold_with_nav_bar.dart';
import 'package:budgetti/features/stats/category_details_screen.dart';
import 'package:budgetti/features/stats/widgets/stats_charts.dart';
import 'package:budgetti/features/stats/widgets/stats_parts.dart';
import 'package:budgetti/features/stats/widgets/stats_period_sheet.dart';
import 'package:budgetti/features/transactions/widgets/day_label.dart';
import 'package:budgetti/features/transactions/widgets/month_ruler.dart';
import 'package:budgetti/models/budget.dart';
import 'package:budgetti/models/period.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// What "Dove sono andati" slices the expenses by.
enum _Dimension { categories, tags }

/// What the chart draws: the running total, or each day on its own.
enum _Mode { cumulative, daily }

/// The keys of the screen, for the tests that drive it.
class StatsKeys {
  StatsKeys._();

  static const filter = Key('stats-filter');
  static const account = Key('stats-account');
  static const sheet = Key('stats-sheet');
  static const error = Key('stats-error');
  static const loading = Key('stats-loading');
}

/// *Statistiche*, as its board draws it (`Statistiche.png`): the instrument's
/// head (title, account, filter), the Mese/Anno and Spese/Entrate/Tutto
/// switches, a ruler of months or years, and a white sheet that reads the
/// period: the figure, the cumulative line against the month before and the
/// budget, three readouts, where the money went. Every number is a rule in
/// `stats_rules.dart` over the own view of the rows; this file draws them.
/// [now] pins "today" for a test; the clock when null.
class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key, this.now});

  final DateTime? now;

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  /// How far the page scrolls before the head says "Dicembre, spese" instead of
  /// the account: the switches and the ruler have left the screen by then.
  static const _collapseAt = 90.0;

  final _scroll = ScrollController();
  bool _collapsed = false;
  _Dimension _dimension = _Dimension.categories;
  _Mode _mode = _Mode.cumulative;

  /// The day a finger is on the chart, null when none (it goes back to today).
  int? _scrub;

  DateTime get _now => widget.now ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final c = _scroll.hasClients && _scroll.offset > _collapseAt;
      if (c != _collapsed) setState(() => _collapsed = c);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _setPeriod(StatsPeriod p) {
    ref.read(selectedStatsPeriodProvider.notifier).set(p);
    setState(() => _scrub = null);
  }

  void _setMonthly(bool monthly, StatsPeriod p) => _setPeriod(
    StatsPeriod(
      year: p.year,
      month: monthly ? (p.year == _now.year ? _now.month : 12) : null,
    ),
  );

  void _openCategory(String name) =>
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              CategoryDetailsScreen(category: name, now: widget.now),
        ),
      );

  Future<void> _chooseAccount() async {
    final accounts = ref.read(accountsProvider).value ?? const [];
    if (accounts.isEmpty) return;
    final l10n = context.l10n;
    final picked = await showChoiceSheet(
      context,
      title: l10n.txFilterByWallet,
      noneLabel: l10n.txAllWallets,
      selectedId: ref.read(statsAccountProvider),
      options: [
        for (final a in accounts) ChoiceOption(id: a.id, title: a.name),
      ],
    );
    if (picked == null || !mounted) return;
    ref.read(statsAccountProvider.notifier).set(picked.id);
    setState(() => _scrub = null);
  }

  void _openPeriod() =>
      showAppSheet(
        context,
        isScrollControlled: true,
        builder: (_) => StatsPeriodSheet(now: widget.now),
      ).then((_) {
        if (mounted) setState(() => _scrub = null);
      });

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final period = ref.watch(selectedStatsPeriodProvider);
    final scope = ref.watch(statsScopeProvider);
    final accountId = ref.watch(statsAccountProvider);
    final accounts = ref.watch(accountsProvider).value ?? const [];
    final account = accounts.where((a) => a.id == accountId).firstOrNull;
    final window = statsWindow(period);
    final rows = ref.watch(
      statsRowsProvider((
        start: window.start,
        end: window.end,
        accountId: accountId,
      )),
    );

    final monthly = period.month != null;
    final month = monthly ? DateTime(period.year, period.month!) : null;
    final scopeWord = switch (scope) {
      StatsScope.expenses => l10n.statsScopeExpenses,
      StatsScope.income => l10n.statsScopeIncome,
      StatsScope.all => l10n.statsScopeAll,
    };
    final summary =
        '${month == null ? '${period.year}' : monthHeading(context, month, _now)}, ${scopeWord.toLowerCase()}';

    return Scaffold(
      backgroundColor: t.body,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _Header(
              subtitle: _collapsed
                  ? summary
                  : account?.name ?? l10n.txAllWallets,
              onAccount: _chooseAccount,
              onFilter: _openPeriod,
            ),
            Expanded(
              child: Stack(
                children: [
                  CustomScrollView(
                    controller: _scroll,
                    slivers: [
                      SliverToBoxAdapter(
                        child: _Controls(
                          period: period,
                          scope: scope,
                          now: _now,
                          onMonthly: (m) => _setMonthly(m, period),
                          onScope: (s) {
                            ref.read(statsScopeProvider.notifier).set(s);
                            setState(() => _scrub = null);
                          },
                          onPeriod: _setPeriod,
                        ),
                      ),
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: DecoratedBox(
                          key: StatsKeys.sheet,
                          decoration: BoxDecoration(
                            color: t.sheet,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(32),
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              kStatsMargin,
                              18,
                              kStatsMargin,
                              DockMetrics.clearance(context),
                            ),
                            child: rows.when(
                              loading: () =>
                                  _Loading(label: _label(context, period)),
                              error: (e, st) => Padding(
                                padding: const EdgeInsets.only(top: 40),
                                child: Center(
                                  child: Text(
                                    l10n.statsError(errorText(context, e, st)),
                                    key: StatsKeys.error,
                                    textAlign: TextAlign.center,
                                    style: StrumentoText.detail.copyWith(
                                      color: t.lampText,
                                    ),
                                  ),
                                ),
                              ),
                              data: (raw) =>
                                  _report(context, raw, period, scope),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  // the sheet keeps its rounded top under the head while it scrolls
                  const Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: IgnorePointer(child: _CornerMask()),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _label(BuildContext context, StatsPeriod p) => p.month == null
      ? '${p.year}'
      : monthHeading(context, DateTime(p.year, p.month!), _now);

  String _monthName(String locale, DateTime m) =>
      (m.year == _now.year ? DateFormat.MMMM(locale) : DateFormat.yMMMM(locale))
          .format(m);

  Widget _report(
    BuildContext context,
    List<Transaction> raw,
    StatsPeriod period,
    StatsScope scope,
  ) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final currency = ref.watch(currencyProvider);
    // budgets belong to the whole ledger, not to an account: one account's
    // spend is read against none
    final budgets = ref.watch(statsAccountProvider) != null
        ? const <Budget>[]
        : ref.watch(budgetsProvider).value ?? const <Budget>[];
    final icons = ref.watch(categoryIconCacheProvider);
    final flow = switch (scope) {
      StatsScope.expenses => StatsFlow.expenses,
      StatsScope.income => StatsFlow.income,
      StatsScope.all => StatsFlow.net,
    };
    // the own share, once, on the raw rows
    final own = ownView(raw);
    final month = period.month == null
        ? null
        : DateTime(period.year, period.month!);

    final hasRows = own.any(
      (t) => period.contains(t.date) && (t.isIncome || t.isExpense),
    );
    if (!hasRows) {
      return _Empty(
        label: _label(context, period),
        title: month == null
            ? l10n.statsEmptyTitleYear('${period.year}')
            : l10n.statsEmptyTitle(DateFormat.MMMM(locale).format(month)),
        body: month == null ? l10n.statsEmptyBodyYear : l10n.statsEmptyBody,
        currency: currency,
        days: month == null ? 31 : daysOfMonth(month),
      );
    }

    final data = statsForPeriod(own, period);
    final head = month == null
        ? _yearHead(context, own, period, flow, currency, locale)
        : _monthHead(
            context,
            own,
            month,
            flow,
            currency,
            locale,
            budgets.fold(0.0, (s, b) => s + b.limit),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...head,
        if (flow != StatsFlow.income)
          ..._where(context, data, own, period, currency, icons, {
            for (final b in budgets) b.category: b.limit,
          }),
      ],
    );
  }

  // ── The month ──────────────────────────────────────────────────────────

  List<Widget> _monthHead(
    BuildContext context,
    List<Transaction> own,
    DateTime month,
    StatsFlow flow,
    NumberFormat currency,
    String locale,
    double limit,
  ) {
    final l10n = context.l10n;
    final days = daysOfMonth(month);
    final today = readingDay(month, _now);
    final isCurrent =
        today == _now.day &&
        month.month == _now.month &&
        month.year == _now.year;
    final prevMonth = DateTime(month.year, month.month - 1);
    final dailyNow = dailyAmounts(own, month, flow);
    final cumulative = runningTotal(dailyNow).sublist(0, today);
    // a month the shorter one cannot draw to its end: the line stops with it
    final prevCumulative = runningTotal(
      dailyAmounts(own, prevMonth, flow),
    ).take(days).toList();
    final day = (_scrub ?? today).clamp(1, today);
    final scrubbing = _scrub != null;
    final value = cumulative[day - 1];
    final prevName = DateFormat.MMMM(locale).format(prevMonth);
    final monthName = _monthName(locale, month);

    final projected = isCurrent
        ? projectedTotal(cumulative.last, today, days)
        : null;
    final budget = flow == StatsFlow.expenses && limit > 0 ? limit : null;
    final lit = projectedOverBudget(
      flow: flow,
      projected: projected,
      budget: limit,
    );
    final before = previousAt(prevCumulative, day);
    final change = changeVs(value, before);

    // The line under the figure: the budget, or while a finger is on the chart
    // what the month before was at the same date.
    String? caption;
    if (scrubbing) {
      caption = l10n.statsSameDate(
        prevName,
        signedWholeMoney(currency, before),
      );
    } else if (budget != null) {
      final b = budgetLine(value, budget);
      caption = b.state == BudgetState.over
          ? l10n.statsBudgetOver(
              wholeMoney(currency, b.amount),
              wholeMoney(currency, budget),
            )
          : isCurrent
          ? l10n.statsBudgetLeft(
              wholeMoney(currency, b.amount),
              daysLeft(month, _now),
            )
          : l10n.statsBudgetUnder(
              wholeMoney(currency, b.amount),
              wholeMoney(currency, budget),
            );
    } else if (flow == StatsFlow.net) {
      final inc = runningTotal(
        dailyAmounts(own, month, StatsFlow.income),
      )[day - 1];
      final out = runningTotal(
        dailyAmounts(own, month, StatsFlow.expenses),
      )[day - 1];
      caption = l10n.statsInOut(
        bareMoney(currency, inc),
        bareMoney(currency, out),
      );
    }

    final date = DateFormat(
      'd MMMM',
      locale,
    ).format(DateTime(month.year, month.month, day));
    final label = scrubbing
        ? l10n.statsReadingDay(
            flow.name,
            date,
            elidesArticle(day) ? 'yes' : 'no',
          )
        : l10n.statsReadingMonth(flow.name, monthName);

    final reading = signedWhole(currency, value);
    final figure = reading.startsWith('−') ? reading.substring(1) : reading;

    final daily = [for (var d = 0; d < today; d++) dailyNow[d]];
    return [
      StatsReading(
        label: label,
        figure: figure,
        sign: reading.startsWith('−')
            ? '−'
            : (flow == StatsFlow.net && value.round() > 0 ? '+' : ''),
        currency: currency,
        caption: caption,
      ),
      const SizedBox(height: 12),
      SectionSwitch<_Mode>(
        title: l10n.statsTrends,
        width: 188,
        options: [
          (value: _Mode.cumulative, label: l10n.statsCumulative),
          (value: _Mode.daily, label: l10n.statsPerDay),
        ],
        value: _mode,
        onChanged: (m) => setState(() {
          _mode = m;
          _scrub = null;
        }),
      ),
      const SizedBox(height: 6),
      if (_mode == _Mode.cumulative)
        CumulativeChart(
          days: days,
          current: cumulative,
          previous: prevCumulative,
          budget: budget,
          projection: projected,
          projectionLit: lit,
          scrub: _scrub,
          onScrub: (d) => setState(() => _scrub = d),
          semanticLabel: '$label ${currency.format(value)}',
          budgetLabel: budget == null
              ? null
              : l10n.statsChartBudget(bareMoney(currency, budget)),
          forecastLabel: projected == null
              ? null
              : l10n.statsChartForecast(bareMoney(currency, projected)),
          previousLabel: prevCumulative.isEmpty
              ? null
              : '$prevName ${bareMoney(currency, prevCumulative.last)}',
          currentLabel:
              '${DateFormat.MMMM(locale).format(month)} ${bareMoney(currency, cumulative.last)}',
        )
      else
        BarsChart(
          values: daily,
          height: CumulativeChart.height,
          highlight: day - 1,
          slots: days,
          average: mean(daily),
          averageLabel: l10n.statsAvgChart(bareMoney(currency, mean(daily))),
          onScrub: (d) => setState(() => _scrub = d),
        ),
      ChartAxis(
        days: days,
        mark: scrubbing ? day : (isCurrent ? today : null),
        markLabel: scrubbing ? '$day' : l10n.statsTodayMark,
      ),
      const SizedBox(height: 14),
      StatTiles(
        tiles: [
          StatTile(
            label: l10n.statsPerDay,
            value: signedWholeMoney(currency, perDay(value, day)),
          ),
          StatTile(
            label: l10n.statsTileVs(prevName),
            value: change == null
                ? '—'
                : '${signedWhole(currency, change, plus: true)}%',
          ),
          if (projected != null)
            StatTile(
              label: l10n.statsPredicted,
              value: signedWholeMoney(currency, projected),
              lamp: flow == StatsFlow.expenses ? lit : null,
            ),
        ],
      ),
      const SizedBox(height: 34),
    ];
  }

  // ── The year ───────────────────────────────────────────────────────────

  List<Widget> _yearHead(
    BuildContext context,
    List<Transaction> own,
    StatsPeriod period,
    StatsFlow flow,
    NumberFormat currency,
    String locale,
  ) {
    final l10n = context.l10n;
    final flows = yearFlows(own, period.year, _now);
    final totals = yearTotals(flows);
    final value = switch (flow) {
      StatsFlow.expenses => totals.expense,
      StatsFlow.income => totals.income,
      StatsFlow.net => totals.net,
    };
    final saved = savedPercent(totals.income, totals.net);
    final reading = signedWhole(currency, value);
    final negative = reading.startsWith('−');
    final letters = [
      for (var m = 1; m <= 12; m++)
        monthLetter(DateTime(period.year, m), locale),
    ];
    return [
      StatsReading(
        label: l10n.statsReadingYear(flow.name, '${period.year}'),
        figure: negative ? reading.substring(1) : reading,
        sign: negative
            ? '−'
            : (flow == StatsFlow.net && value.round() > 0 ? '+' : ''),
        currency: currency,
        caption: flow == StatsFlow.net
            ? [
                l10n.statsInOut(
                  bareMoney(currency, totals.income),
                  bareMoney(currency, totals.expense),
                ),
                if (saved != null && saved >= 0) l10n.statsSavedPct(saved),
              ].join(' ')
            : null,
      ),
      const SizedBox(height: 18),
      FlowLegend(flow: flow, l10n: l10n),
      const SizedBox(height: 22),
      YearFlowChart(
        flows: flows,
        letters: letters,
        lossMonths: flow == StatsFlow.net ? lossMonths(flows, _now) : const [],
        showIncome: flow != StatsFlow.expenses,
        showExpense: flow != StatsFlow.income,
      ),
      const SizedBox(height: 18),
      Text(
        l10n.statsMonthByMonth,
        style: StrumentoText.section.copyWith(
          color: StrumentoTokens.of(context).ink,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 6),
      MonthTable(
        flows: flows,
        average: monthlyAverage(flows),
        currency: currency,
        locale: locale,
        monthLabel: l10n.statsMonth,
        incomeLabel: l10n.statsScopeIncome,
        expenseLabel: l10n.statsColExpenses,
        netLabel: l10n.statsColNet,
        averageLabel: l10n.statsAverage,
      ),
      const SizedBox(height: 34),
    ];
  }

  // ── Where the money went ───────────────────────────────────────────────

  List<Widget> _where(
    BuildContext context,
    StatsData data,
    List<Transaction> own,
    StatsPeriod period,
    NumberFormat currency,
    Map<String, IconData> icons,
    Map<String, double> limits,
  ) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final tags = _dimension == _Dimension.tags;
    // a budget is a month's
    final rows = breakdown(
      tags ? data.tagTotals : data.categoryTotals,
      data.totalExpenses,
      budgets: tags || period.month == null ? const {} : limits,
    );
    return [
      SectionSwitch<_Dimension>(
        title: l10n.statsWhereTo,
        width: 172,
        options: [
          (value: _Dimension.categories, label: l10n.statsCategories),
          (value: _Dimension.tags, label: l10n.commonTags),
        ],
        value: _dimension,
        onChanged: (d) => setState(() => _dimension = d),
      ),
      const SizedBox(height: 4),
      if (!tags && rows.any((r) => r.tick != null)) ...[
        BreakdownLegend(
          budget: l10n.statsLegendBudget,
          over: l10n.statsLegendOver,
        ),
        const SizedBox(height: 10),
      ],
      if (rows.isEmpty)
        // nothing tagged says so; categories with no expense have nothing to say
        if (tags)
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Text(
              l10n.statsNoTagsHint,
              style: StrumentoText.detail.copyWith(color: t.soft),
            ),
          )
        else
          const SizedBox.shrink()
      else
        BreakdownList(
          rows: rows,
          currency: currency,
          iconOf: tags
              ? (_) => Icons.sell_outlined
              : (n) => icons[n] ?? Icons.category_outlined,
          onOpen: tags ? null : _openCategory,
        ),
      if (tags && rows.isNotEmpty) ...[
        const SizedBox(height: 18),
        StatsNote(
          l10n.statsTagsNote(wholeMoney(currency, untaggedSpend(own, period))),
        ),
      ],
    ];
  }
}

/// The head: the title, the account under it, the filter key.
class _Header extends StatelessWidget {
  const _Header({
    required this.subtitle,
    required this.onAccount,
    required this.onFilter,
  });

  final String subtitle;
  final VoidCallback onAccount;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(kStatsMargin, 16, kStatsMargin, 0),
      child: SizedBox(
        height: 69.5,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              child: Text(
                l10n.statsTitle,
                style: StrumentoText.title.copyWith(color: t.ink, height: 1.2),
              ),
            ),
            Positioned(
              right: 0,
              top: 8.5,
              child: RoundKey(
                key: StatsKeys.filter,
                icon: Icons.filter_list,
                label: l10n.txFilters,
                onPressed: onFilter,
              ),
            ),
            Positioned(
              left: 0,
              top: 27,
              child: Semantics(
                button: true,
                child: InkWell(
                  key: StatsKeys.account,
                  onTap: onAccount,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      // ponytail: 42, not 48: the board's rhythm leaves no room
                      minHeight: 42,
                      maxWidth: 240,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: StrumentoText.detail.copyWith(color: t.soft),
                          ),
                        ),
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
    );
  }
}

/// The two switches and the ruler of the period: months in a month view, years
/// in a year view, the same scale.
class _Controls extends StatelessWidget {
  const _Controls({
    required this.period,
    required this.scope,
    required this.now,
    required this.onMonthly,
    required this.onScope,
    required this.onPeriod,
  });

  final StatsPeriod period;
  final StatsScope scope;
  final DateTime now;
  final ValueChanged<bool> onMonthly;
  final ValueChanged<StatsScope> onScope;
  final ValueChanged<StatsPeriod> onPeriod;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final month = period.month;
    final selected = DateTime(period.year, month ?? 1);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Expanded(
                flex: 10,
                child: InstrumentSegments<bool>(
                  options: [
                    (value: true, label: l10n.statsMonth),
                    (value: false, label: l10n.statsYear),
                  ],
                  value: month != null,
                  onChanged: onMonthly,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 19,
                child: InstrumentSegments<StatsScope>(
                  options: [
                    (
                      value: StatsScope.expenses,
                      label: l10n.statsScopeExpenses,
                    ),
                    (value: StatsScope.income, label: l10n.statsScopeIncome),
                    (value: StatsScope.all, label: l10n.statsScopeAll),
                  ],
                  value: scope,
                  onChanged: onScope,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(kStatsMargin, 9, kStatsMargin, 0),
          child: month == null
              ? MonthRuler(
                  months: [
                    for (final y in rulerYears(period.year, now)) DateTime(y),
                  ],
                  selected: selected,
                  nameOf: (m, _) => '${m.year}',
                  fullOf: (m, _) => '${m.year}',
                  onSelect: (m) => onPeriod(StatsPeriod(year: m.year)),
                  onStep: (d) => onPeriod(
                    StatsPeriod(year: stepYear(period.year, d, now)),
                  ),
                )
              : MonthRuler(
                  months: rulerMonths(selected, now),
                  selected: selected,
                  onSelect: (m) =>
                      onPeriod(StatsPeriod(year: m.year, month: m.month)),
                  onStep: (d) {
                    final m = stepMonth(selected, d, now);
                    onPeriod(StatsPeriod(year: m.year, month: m.month));
                  },
                ),
        ),
      ],
    );
  }
}

/// Two small masks that give the sheet's top its rounded corners at the head's
/// edge: over the grey controls they are invisible, over the sheet scrolled up
/// under the head they are the corners.
class _CornerMask extends StatelessWidget {
  const _CornerMask();

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(double.infinity, 32),
    painter: _CornerPainter(StrumentoTokens.of(context).body),
  );
}

class _CornerPainter extends CustomPainter {
  _CornerPainter(this.colour);

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    const r = 32.0;
    final paint = Paint()..color = colour;
    for (final left in [true, false]) {
      final x = left ? 0.0 : size.width - r;
      final corner = Path()..addRect(Rect.fromLTWH(x, 0, r, r));
      final disc = Path()
        ..addOval(
          Rect.fromCircle(
            center: Offset(left ? r : size.width - r, r),
            radius: r,
          ),
        );
      canvas.drawPath(
        Path.combine(PathOperation.difference, corner, disc),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_CornerPainter old) => old.colour != colour;
}

/// A period that holds nothing: the display says so in its own language (dashes,
/// a title, what to do) and the scale stays, as an instrument that is off and not broken.
class _Empty extends StatelessWidget {
  const _Empty({
    required this.label,
    required this.title,
    required this.body,
    required this.currency,
    required this.days,
  });

  final String label;
  final String title;
  final String body;
  final NumberFormat currency;
  final int days;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return StatsReading(
      label: label,
      figure: null,
      currency: currency,
      title: title,
      caption: body,
      footer: Column(
        children: [
          TickRuler(count: days, filled: 0, weekly: true),
          DecoratedBox(
            decoration: BoxDecoration(
              color: t.soft.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(2),
            ),
            child: const SizedBox(height: 4, width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// The sheet while the rows load: the label, dashes where the figure goes and a
/// bar where the line will be.
class _Loading extends StatelessWidget {
  const _Loading({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final bar = Color.alphaBlend(t.ink.withValues(alpha: 0.09), t.sheet);
    return Column(
      key: StatsKeys.loading,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Consumer(
          builder: (context, ref, _) => StatsReading(
            label: label,
            figure: null,
            currency: ref.watch(currencyProvider),
          ),
        ),
        const SizedBox(height: 30),
        ShimmerLoading(
          baseColor: bar,
          highlightColor: Color.alphaBlend(
            t.ink.withValues(alpha: 0.05),
            t.sheet,
          ),
          child: Skeleton(height: 150, borderRadius: 22, color: bar),
        ),
      ],
    );
  }
}
