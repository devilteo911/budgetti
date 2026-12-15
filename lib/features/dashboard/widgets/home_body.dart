import 'package:budgetti/core/home_rules.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/router/app_router.dart'
    show pivaDeadlinesLocation, reviewInboxPath;
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/core/widgets/instrument/tick_ruler.dart';
import 'package:budgetti/features/home/scaffold_with_nav_bar.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// The Home, as the Home board draws it: the balance, this month's budget
/// against its pace, four keys, and what is coming. Every number is read from a
/// rule in `home_rules.dart`; this file only draws them. [now] pins "today" for
/// a test; the clock when null.
class HomeBody extends ConsumerWidget {
  const HomeBody({super.key, this.now});

  final DateTime? now;

  static const _margin = 26.0;

  /// The four keys sit wider than the text above them (the board: 10 px), so
  /// "Da ricevere" has room.
  static const _keysMargin = 10.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = now ?? DateTime.now();
    final t = StrumentoTokens.of(context);
    final locale = Localizations.localeOf(context).toString();
    final currency = ref.watch(currencyProvider);

    final accounts = ref.watch(accountsProvider).value ?? const [];
    final balance = ref.watch(dashboardStatsProvider).value?.totalBalance ?? 0;
    final budgets = ref.watch(budgetsProvider).value ?? const [];
    final spending = ref.watch(budgetStatsProvider).value ?? const {};
    final plans = ref.watch(installmentsProvider).value ?? const [];
    final rows = ref.watch(pivaDeadlinesProvider);
    final drafts = ref.watch(reviewInboxCountProvider);
    final owed = ref.watch(toReceiveProvider).value?.total ?? 0;

    final limit = budgets.fold<double>(0, (s, b) => s + b.limit);
    final spent = budgets.fold<double>(
      0,
      (s, b) => s + (spending[b.category] ?? 0),
    );
    final pace = budgetPace(spent, limit, today);
    final facts = LampFacts(
      drafts: drafts,
      deadlines: rows,
      budgetSpent: spent,
      budgetLimit: limit,
    );
    bool lit(LampSection s) => lampLit(s, facts, today);

    final piva = pivaKeyState(rows, today);
    final running = plans.where((p) => p.isActive(today)).length;

    final keys = _keys(
      context,
      currency: currency,
      drafts: drafts,
      piva: piva,
      running: running,
      owed: owed,
      lit: lit,
      locale: locale,
    );

    final coming = upcoming(rows, plans, today);
    const pad = EdgeInsets.symmetric(horizontal: _margin);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: pad,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            toBeginningOfSentenceCase(
                              DateFormat('EEEE d MMMM', locale).format(today),
                              locale,
                            )!,
                            style: StrumentoText.text.copyWith(color: t.soft),
                          ),
                        ),
                        Text(
                          'budgetti',
                          style: StrumentoText.value.copyWith(
                            fontWeight: FontWeight.w700,
                            color: t.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: pad,
                    child: _AccountsRow(count: accounts.length),
                  ),
                  // the balance rises into the empty half of the 48 px target of
                  // "Conti ›", as the board draws it; it takes no tap
                  Padding(
                    padding: pad,
                    child: IgnorePointer(
                      child: Transform.translate(
                        offset: const Offset(0, -12),
                        child: _Figure(currency: currency, value: balance),
                      ),
                    ),
                  ),
                  const SizedBox(height: 23),
                  Padding(
                    padding: pad,
                    child: limit > 0
                        ? _Budget(
                            pace: pace,
                            today: today,
                            lamp: lit(LampSection.budget),
                            currency: currency,
                          )
                        : const _NoBudget(),
                  ),
                  const SizedBox(height: 28),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: _keysMargin,
                    ),
                    child: Row(
                      children: [
                        for (final k in keys) Expanded(child: _HomeKey(k)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                ],
              ),
            ),
          ),
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: _Coming(
            items: coming,
            currency: currency,
            locale: locale,
            clearance: DockMetrics.clearance(context),
          ),
        ),
      ],
    );
  }
}

List<_KeySpec> _keys(
  BuildContext context, {
  required NumberFormat currency,
  required int drafts,
  required PivaKeyState piva,
  required int running,
  required double owed,
  required bool Function(LampSection) lit,
  required String locale,
}) {
  final l10n = context.l10n;
  return [
    _KeySpec(
      name: 'review',
      icon: Icons.inbox_outlined,
      label: l10n.txReviewInbox,
      state: drafts > 0 ? l10n.homeKeyNew(drafts) : l10n.homeNothing,
      lamp: lit(LampSection.review),
      onPressed: () => context.push(reviewInboxPath),
    ),
    _KeySpec(
      name: 'piva',
      icon: Icons.request_quote_outlined,
      label: l10n.pivaTitle,
      state: switch (piva.kind) {
        PivaKeyKind.none => l10n.homeNothing,
        PivaKeyKind.overdue => l10n.homeOverdue,
        PivaKeyKind.soon => l10n.homeInDays(piva.days),
        PivaKeyKind.later => DateFormat('d MMMM', locale).format(piva.day!),
      },
      lamp: lit(LampSection.piva),
      onPressed: () => context.push('/piva'),
    ),
    _KeySpec(
      name: 'rates',
      icon: Icons.pie_chart_outline,
      label: l10n.homeKeyRates,
      state: running > 0 ? l10n.homeRunning(running) : l10n.homeNothing,
      lamp: lit(LampSection.rates),
      onPressed: () => context.push('/installments'),
    ),
    _KeySpec(
      name: 'toReceive',
      icon: Icons.south_west,
      label: l10n.dashToReceive,
      state: owed > 0
          ? (owed == owed.roundToDouble()
                ? _whole(currency, owed)
                : currency.format(owed))
          : l10n.homeNothing,
      lamp: lit(LampSection.toReceive),
      // wired in its own ticket, with the Da ricevere screen
      onPressed: null,
    ),
  ];
}

/// `12.480,32`: the figure with its cents and no currency, which the Home draws
/// apart (the balance) or leaves out (the rows of In arrivo, as the board does).
String _plain(NumberFormat c, double v) => NumberFormat.currency(
  locale: c.locale,
  symbol: '',
  decimalDigits: 2,
).format(v).trim();

/// `3.800 €`: whole euros with the currency, where the locale puts it.
String _whole(NumberFormat c, double v) => NumberFormat.currency(
  locale: c.locale,
  symbol: c.currencySymbol,
  decimalDigits: 0,
).format(v);

/// `2.584`: whole euros, no currency ("Spesi 2.584 di 3.800 €" says it once).
String _bare(NumberFormat c, double v) => NumberFormat.decimalPatternDigits(
  locale: c.locale,
  decimalDigits: 0,
).format(v);

// ── The balance ───────────────────────────────────────────────────────────

class _AccountsRow extends StatelessWidget {
  const _AccountsRow({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final soft = StrumentoText.detail.copyWith(color: t.soft);
    return Row(
      children: [
        Expanded(child: Text(context.l10n.homeBalanceOn(count), style: soft)),
        // the whole row is the target, at least 48 high
        Semantics(
          button: true,
          child: InkWell(
            onTap: () => context.push('/settings/wallets'),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.l10n.dashWalletsLabel, style: soft),
                  ExcludeSemantics(child: Text(' ›', style: soft)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The balance: the whole part large, the cents and the currency small beside it
/// (the currency where the locale puts it: after in Italian, before in English).
class _Figure extends StatelessWidget {
  const _Figure({required this.currency, required this.value});

  final NumberFormat currency;
  final double value;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final plain = _plain(currency, value);
    final cut = plain.lastIndexOf(currency.symbols.DECIMAL_SEP);
    final big = StrumentoText.figure.copyWith(color: t.ink, height: 1);
    final small = big.copyWith(fontSize: 28);
    final symbol = currency.currencySymbol;
    final before = currency.positivePrefix.trim().isNotEmpty;
    return Semantics(
      label: currency.format(value),
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            if (before) Text(symbol, style: small),
            Text(plain.substring(0, cut), style: big),
            Text(
              before ? plain.substring(cut) : '${plain.substring(cut)} $symbol',
              style: small,
            ),
          ],
        ),
      ),
    );
  }
}

// ── The budget ────────────────────────────────────────────────────────────

class _NoBudget extends StatelessWidget {
  const _NoBudget();

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => context.push('/budgets'),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.dashSetUpBudgets,
                  style: StrumentoText.value.copyWith(
                    fontWeight: FontWeight.w600,
                    color: t.ink,
                  ),
                ),
              ),
              Icon(Icons.chevron_right, size: 18, color: t.soft),
            ],
          ),
        ),
      ),
    );
  }
}

class _Budget extends StatelessWidget {
  const _Budget({
    required this.pace,
    required this.today,
    required this.lamp,
    required this.currency,
  });

  final BudgetPace pace;
  final DateTime today;
  final bool lamp;
  final NumberFormat currency;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final days = pace.days;
    final soft = StrumentoText.detail.copyWith(color: t.soft);
    final label = StrumentoText.label.copyWith(color: t.soft);
    return Column(
      key: const Key('home-budget'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // spaceBetween, not an Expanded: the right text sits flush against the
        // margin whatever the left one measures, and both give way (ellipsis)
        // when the month and the wording do not fit side by side
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      l10n.homeBudgetOf(
                        DateFormat('MMMM', locale).format(today),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: StrumentoText.value.copyWith(
                        fontWeight: FontWeight.w600,
                        color: t.ink,
                      ),
                    ),
                  ),
                  if (lamp) ...[const SizedBox(width: 8), const Lamp(on: true)],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                pace.over
                    ? l10n.homeBudgetOver(_whole(currency, -pace.free))
                    : l10n.homeBudgetFree(_whole(currency, pace.free)),
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: soft,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ExcludeSemantics(
          child: TickRuler(
            count: days,
            filled: today.day,
            weekly: true,
            markerAt: today.day / days,
          ),
        ),
        const SizedBox(height: 1),
        _Bar(pace),
        const SizedBox(height: 5),
        // "oggi" sits under its tick; on the first and the last day it takes the
        // place of the number that would be under it
        Stack(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(today.day == 1 ? '' : '1', style: label),
                Text(today.day == days ? '' : '$days', style: label),
              ],
            ),
            Align(
              alignment: Alignment(
                days > 1 ? 2 * (today.day - 1) / (days - 1) - 1 : 0,
                0,
              ),
              child: Text(
                l10n.homeToday,
                style: label.copyWith(
                  fontWeight: FontWeight.w600,
                  color: t.ink,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        Text(
          pace.aheadEuros > 0
              ? l10n.homeBudgetAhead(
                  _bare(currency, pace.spent),
                  _whole(currency, pace.limit),
                  _whole(currency, pace.aheadEuros.toDouble()),
                )
              : l10n.homeBudgetUnder(
                  _bare(currency, pace.spent),
                  _whole(currency, pace.limit),
                ),
          style: soft,
        ),
      ],
    );
  }
}

/// What has been spent: dark up to the pace, orange beyond it, on a pale track.
class _Bar extends StatelessWidget {
  const _Bar(this.pace);

  final BudgetPace pace;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) => ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: SizedBox(
            height: 3,
            width: box.maxWidth,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ColoredBox(color: t.soft.withValues(alpha: 0.25)),
                ),
                Positioned(
                  left: 0,
                  width: box.maxWidth * pace.spentFraction,
                  top: 0,
                  bottom: 0,
                  child: ColoredBox(color: t.lamp),
                ),
                Positioned(
                  left: 0,
                  width: box.maxWidth * pace.inPaceFraction,
                  top: 0,
                  bottom: 0,
                  child: ColoredBox(color: t.ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── The keys ──────────────────────────────────────────────────────────────

class _KeySpec {
  const _KeySpec({
    required this.name,
    required this.icon,
    required this.label,
    required this.state,
    required this.lamp,
    required this.onPressed,
  });

  final String name;
  final IconData icon;
  final String label;
  final String state;
  final bool lamp;
  final VoidCallback? onPressed;
}

class _HomeKey extends StatelessWidget {
  const _HomeKey(this.spec);

  final _KeySpec spec;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Column(
      children: [
        RoundKey(
          key: Key('home-key-${spec.name}'),
          icon: spec.icon,
          label: '${spec.label}, ${spec.state}',
          size: 60,
          lamp: spec.lamp,
          onPressed: spec.onPressed,
        ),
        const SizedBox(height: 11),
        ExcludeSemantics(
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  spec.label,
                  style: StrumentoText.label.copyWith(
                    fontWeight: FontWeight.w600,
                    color: t.ink,
                  ),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  spec.state,
                  // a lit key's state reads in ink, a calm one's in grey
                  style: StrumentoText.label.copyWith(
                    color: spec.lamp ? t.ink : t.soft,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── In arrivo ─────────────────────────────────────────────────────────────

class _Coming extends StatelessWidget {
  const _Coming({
    required this.items,
    required this.currency,
    required this.locale,
    required this.clearance,
  });

  final List<UpcomingItem> items;
  final NumberFormat currency;
  final String locale;
  final double clearance;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: t.sheet,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      padding: EdgeInsets.fromLTRB(
        HomeBody._margin,
        21,
        HomeBody._margin,
        clearance,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.homeComingUp,
            style: StrumentoText.section.copyWith(color: t.ink),
          ),
          const SizedBox(height: 2),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                l10n.homeNothing,
                style: StrumentoText.detail.copyWith(color: t.soft),
              ),
            ),
          for (var i = 0; i < items.length; i++)
            _ComingRow(
              items[i],
              currency: currency,
              locale: locale,
              divided: i > 0,
            ),
        ],
      ),
    );
  }
}

class _ComingRow extends StatelessWidget {
  const _ComingRow(
    this.item, {
    required this.currency,
    required this.locale,
    required this.divided,
  });

  final UpcomingItem item;
  final NumberFormat currency;
  final String locale;
  final bool divided;

  String _subtitle(AppLocalizations l10n) {
    if (item.kind == UpcomingKind.rate) {
      return l10n.homeRateOf(item.rateNumber!, item.rateTotal!);
    }
    return switch (deadlineWhen(item.daysAway)) {
      DeadlineWhen.overdue => '${l10n.pivaTitle}, ${l10n.homeOverdue}',
      DeadlineWhen.soon =>
        '${l10n.pivaTitle}, ${l10n.homeInDays(item.daysAway)}',
      DeadlineWhen.later => l10n.pivaTitle,
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    return Column(
      children: [
        if (divided)
          Divider(
            height: 1,
            thickness: 1,
            color: t.soft.withValues(alpha: 0.13),
          ),
        Semantics(
          button: true,
          child: InkWell(
            onTap: () => context.push(
              item.kind == UpcomingKind.rate
                  ? '/installments'
                  : pivaDeadlinesLocation,
            ),
            child: MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 13),
                child: Row(
                  children: [
                    SizedBox(
                      width: 40,
                      child: Column(
                        children: [
                          Text(
                            '${item.day.day}',
                            style: StrumentoText.name.copyWith(
                              fontWeight: FontWeight.w500,
                              height: 1,
                              color: t.ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('MMM', locale).format(item.day),
                            style: StrumentoText.label.copyWith(
                              height: 1.1,
                              color: t.soft,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.kind == UpcomingKind.rate
                                ? l10n.homeRateTitle(item.title)
                                : item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: StrumentoText.value.copyWith(
                              fontWeight: FontWeight.w600,
                              height: 1.2,
                              color: t.ink,
                            ),
                          ),
                          Text(
                            _subtitle(l10n),
                            style: StrumentoText.detail.copyWith(
                              height: 1.2,
                              color: t.soft,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '−${_plain(currency, item.amount)}',
                      style: StrumentoText.value.copyWith(
                        fontWeight: FontWeight.w600,
                        color: t.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
