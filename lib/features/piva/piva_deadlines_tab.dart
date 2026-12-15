import 'package:budgetti/core/home_rules.dart'
    show LampFacts, LampSection, daysBetween, lampLit;
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/piva_rules.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:budgetti/features/piva/piva_calendar.dart';
import 'package:budgetti/features/piva/piva_format.dart';
import 'package:budgetti/features/piva/piva_parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// The route of "Tutte le scadenze".
const pivaAllDeadlinesPath = '/piva/deadlines';

/// The keys of the tab, for the tests that follow a tap.
class PivaDeadlinesKeys {
  PivaDeadlinesKeys._();

  static const markPaid = Key('piva-mark-paid');
  static const all = Key('piva-all-deadlines');
  static Key group(DateTime day) =>
      ValueKey('piva-then-${day.year}-${day.month}-${day.day}');
}

/// *Prima le scadenze*: the display of the next deadline (the amount, what it
/// is, how far, the ruler of its month and the button that marks it paid), the
/// three tiles under it, and what follows, by day, on the sheet. Every number
/// is a rule in `piva_rules.dart` over the engine's calendar; nothing fiscal is
/// computed here.
class PivaDeadlinesTab extends ConsumerWidget {
  const PivaDeadlinesTab({super.key, required this.calendar});

  final PivaCalendar calendar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final currency = ref.watch(currencyProvider);
    final now = calendar.now;
    final rows = calendar.rows;
    final next = nextPivaDeadline(rows, now);
    final tiles = scadenzeTiles(rows, now);
    final groups = thenGroups(rows, now);
    final due = next?.dueDate;

    final display = InstrumentDisplay(
      label: l10n.pivaDlNext,
      figure: next == null ? null : plainMoney(currency, next.amount),
      unit: currency.currencySymbol,
      figureStyle: StrumentoText.figureHero,
      title: next == null ? null : pivaNoBreak(next.label),
      caption: next == null || due == null
          ? l10n.pivaDlNothingUpcoming
          : l10n.pivaNextLine(
              pivaWeekdayDay(due, locale),
              l10n.pivaWhen(daysBetween(now, due)),
            ),
      // the section's lamp, the Home key's: any deadline that needs a decision
      // (an official one past its day too, though it is not the next)
      lamp: lampLit(LampSection.piva, LampFacts(deadlines: rows), now),
      footer: Column(
        children: [
          PivaDayRuler(
            ruler: dayRuler(next, now),
            todayLabel: l10n.pivaRulerToday,
            locale: locale,
          ),
          if (next != null) ...[
            const SizedBox(height: 14),
            BarButton(
              key: PivaDeadlinesKeys.markPaid,
              label: l10n.pivaDlMarkPaid,
              wide: true,
              onPressed: () => calendar.markPaid(context, ref, next),
            ),
          ],
        ],
      ),
    );

    return PivaPage(
      head: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          child: display,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
          child: Row(
            children: [
              Expanded(
                child: PivaFigureTile(
                  // another year says so: "Entro giugno" could be this June
                  label: l10n.pivaTileBy(
                    DateFormat(
                      tiles.month.year == now.year ? 'MMMM' : 'MMMM y',
                      locale,
                    ).format(tiles.month),
                  ),
                  value: wholeMoney(currency, tiles.monthSum),
                  sub: l10n.pivaDlCount(tiles.monthCount),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: PivaFigureTile(
                  label: l10n.pivaDlOverdue,
                  value: wholeMoney(currency, tiles.overdue),
                  sub: tiles.overdueCount == 0
                      ? l10n.pivaDlNone
                      : l10n.pivaDlCount(tiles.overdueCount),
                  // 0 € past its day is no payment late (the lamp rule's)
                  lit: tiles.overdue > 0,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: PivaFigureTile(
                  label: l10n.pivaDlNotRecorded,
                  value: wholeMoney(currency, tiles.unrecorded),
                  sub: tiles.unrecordedCount == 0
                      ? l10n.pivaDlNone
                      : l10n.pivaDlPastCount(tiles.unrecordedCount),
                ),
              ),
            ],
          ),
        ),
      ],
      sheet: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final g in groups) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                l10n.pivaThenIn('${g.year}'),
                style: StrumentoText.text.copyWith(
                  color: t.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (final d in g.days)
              _DayRow(
                key: PivaDeadlinesKeys.group(d.day),
                group: d,
                locale: locale,
                currency: currency,
              ),
          ],
          Pressable(
            key: PivaDeadlinesKeys.all,
            onPressed: () => context.push(pivaAllDeadlinesPath),
            pressedScale: 0.99,
            builder: (context, pressed) => Semantics(
              button: true,
              label: l10n.pivaAllDeadlines,
              excludeSemantics: true,
              onTap: () => context.push(pivaAllDeadlinesPath),
              child: SizedBox(
                height: 52,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.pivaAllDeadlines,
                        style: StrumentoText.value.copyWith(
                          color: t.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(Icons.chevron_right, color: t.ink, size: 22),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A day of "Poi": hollow dot for an estimate, filled for the accountant's
/// figure, the day, how many rows it sums ("3 voci, stima") and the sum.
class _DayRow extends StatelessWidget {
  const _DayRow({
    super.key,
    required this.group,
    required this.locale,
    required this.currency,
  });

  final DayGroup group;
  final String locale;
  final NumberFormat currency;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final day = pivaDay(group.day, locale);
    final sub =
        '${l10n.pivaItems(group.count)}, ${group.official ? l10n.pivaKindOfficial : l10n.pivaKindEstimate}';
    final sum = plainMoney(currency, group.sum);
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: t.soft.withValues(alpha: 0.2)),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            children: [
              SizedBox(
                width: kPivaMargin,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: PivaSignMark(
                    group.lit
                        ? DeadlineSign.lit
                        : group.official
                        ? DeadlineSign.official
                        : DeadlineSign.estimate,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      day,
                      style: StrumentoText.value.copyWith(
                        color: t.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      sub,
                      style: StrumentoText.detail.copyWith(color: t.soft),
                    ),
                  ],
                ),
              ),
              Text(
                sum,
                style: StrumentoText.value.copyWith(
                  color: t.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
