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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = now ?? DateTime.now();
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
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

    // "Spesi 2.584 di 3.800 €": the first figure is bare, the second carries the €
    String bare(double v) => NumberFormat.decimalPatternDigits(
      locale: currency.locale,
      decimalDigits: 0,
    ).format(v);
    String whole(double v) => NumberFormat.currency(
      locale: currency.locale,
      symbol: currency.currencySymbol,
      decimalDigits: 0,
    ).format(v);

    final keys = [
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
                  ? whole(owed)
                  : currency.format(owed))
            : l10n.homeNothing,
        lamp: lit(LampSection.toReceive),
        // wired in its own ticket, with the Da ricevere screen
        onPressed: null,
      ),
    ];

    final coming = upcoming(rows, plans, today);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(_margin, 16, _margin, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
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
                  const SizedBox(height: 28),
                  _AccountsRow(count: accounts.length),
                  _Figure(currency: currency, value: balance),
                  const SizedBox(height: 34),
                  if (limit > 0)
                    _Budget(
                      pace: pace,
                      today: today,
                      lamp: lit(LampSection.budget),
                      whole: whole,
                      bare: bare,
                    )
                  else
                    const _NoBudget(),
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      for (final k in keys) Expanded(child: _HomeKey(k)),
                    ],
                  ),
                  const SizedBox(height: 28),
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
        InkResponse(
          onTap: () => context.push('/settings/wallets'),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(context.l10n.homeAccountsLink, style: soft),
                Icon(Icons.chevron_right, size: 18, color: t.soft),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The balance: the whole part large, the cents and the currency small beside it.
class _Figure extends StatelessWidget {
  const _Figure({required this.currency, required this.value});

  final NumberFormat currency;
  final double value;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final plain = NumberFormat.currency(
      locale: currency.locale,
      symbol: '',
      decimalDigits: 2,
    ).format(value).trim();
    final cut = plain.lastIndexOf(currency.symbols.DECIMAL_SEP);
    final big = StrumentoText.figure.copyWith(color: t.ink);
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
            Text(plain.substring(0, cut), style: big),
            Text(
              '${plain.substring(cut)} ${currency.currencySymbol}',
              style: big.copyWith(fontSize: 28),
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
    return InkResponse(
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
    );
  }
}

class _Budget extends StatelessWidget {
  const _Budget({
    required this.pace,
    required this.today,
    required this.lamp,
    required this.whole,
    required this.bare,
  });

  final BudgetPace pace;
  final DateTime today;
  final bool lamp;
  final String Function(double) whole;
  final String Function(double) bare;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final days = DateTime(today.year, today.month + 1, 0).day;
    final soft = StrumentoText.detail.copyWith(color: t.soft);
    return Column(
      key: const Key('home-budget'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              l10n.homeBudgetOf(DateFormat('MMMM', locale).format(today)),
              style: StrumentoText.value.copyWith(
                fontWeight: FontWeight.w600,
                color: t.ink,
              ),
            ),
            if (lamp) ...[
              const SizedBox(width: 8),
              const Lamp(on: true),
            ],
            const Spacer(),
            Text(
              pace.over
                  ? l10n.homeBudgetOver(whole(-pace.free))
                  : l10n.homeBudgetFree(whole(pace.free)),
              style: soft,
            ),
          ],
        ),
        const SizedBox(height: 14),
        ExcludeSemantics(
          child: TickRuler(
            count: days,
            filled: today.day,
            marker: today.day - 1,
          ),
        ),
        const SizedBox(height: 4),
        _Bar(pace),
        const SizedBox(height: 8),
        Stack(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('1', style: StrumentoText.label.copyWith(color: t.soft)),
                Text(
                  '$days',
                  style: StrumentoText.label.copyWith(color: t.soft),
                ),
              ],
            ),
            Align(
              alignment: Alignment(
                days > 1 ? 2 * (today.day - 1) / (days - 1) - 1 : 0,
                0,
              ),
              child: Text(
                l10n.homeToday,
                style: StrumentoText.label.copyWith(
                  fontWeight: FontWeight.w600,
                  color: t.ink,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          pace.aheadEuros > 0
              ? l10n.homeBudgetAhead(
                  bare(pace.spent),
                  whole(pace.limit),
                  whole(pace.aheadEuros.toDouble()),
                )
              : l10n.homeBudgetUnder(bare(pace.spent), whole(pace.limit)),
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
    double frac(double v) => pace.limit <= 0 ? 0 : (v / pace.limit).clamp(0, 1);
    final inPace = frac(pace.spent < pace.pace ? pace.spent : pace.pace);
    final spent = frac(pace.spent);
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
                  width: box.maxWidth * spent,
                  top: 0,
                  bottom: 0,
                  child: ColoredBox(color: t.lamp),
                ),
                Positioned(
                  left: 0,
                  width: box.maxWidth * inPace,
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
        const SizedBox(height: 6),
        ExcludeSemantics(
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  spec.label,
                  style: StrumentoText.label.copyWith(
                    fontWeight: FontWeight.w500,
                    color: t.ink,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  spec.state,
                  style: StrumentoText.label.copyWith(color: t.soft),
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
        22,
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
          const SizedBox(height: 6),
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
    if (item.daysAway < 0) return '${l10n.pivaTitle}, ${l10n.homeOverdue}';
    if (item.daysAway <= lampWindowDays) {
      return '${l10n.pivaTitle}, ${l10n.homeInDays(item.daysAway)}';
    }
    return l10n.pivaTitle;
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final amount = NumberFormat.currency(
      locale: currency.locale,
      symbol: '',
      decimalDigits: 2,
    ).format(item.amount).trim();
    return Column(
      children: [
        if (divided)
          Divider(height: 1, thickness: 1, color: t.soft.withValues(alpha: 0.2)),
        InkWell(
          onTap: () => context.push(
            item.kind == UpcomingKind.rate
                ? '/installments'
                : pivaDeadlinesLocation,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                SizedBox(
                  width: 40,
                  child: Column(
                    children: [
                      Text(
                        '${item.day.day}',
                        style: StrumentoText.name.copyWith(
                          fontWeight: FontWeight.w400,
                          color: t.ink,
                        ),
                      ),
                      Text(
                        DateFormat('MMM', locale).format(item.day),
                        style: StrumentoText.label.copyWith(color: t.soft),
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
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: StrumentoText.value.copyWith(color: t.ink),
                      ),
                      Text(
                        _subtitle(context.l10n),
                        style: StrumentoText.detail.copyWith(color: t.soft),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '−$amount',
                  style: StrumentoText.value.copyWith(color: t.ink),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
