import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/piva_rules.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/features/piva/piva_format.dart';
import 'package:budgetti/features/piva/piva_parts.dart';
import 'package:budgetti/features/piva/piva_view.dart';
import 'package:budgetti/features/stats/widgets/stats_charts.dart';
import 'package:budgetti/features/stats/widgets/stats_parts.dart';
import 'package:budgetti/l10n/app_localizations.dart';
import 'package:budgetti/models/piva.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// *Compensi*: the year ruler on the grey, then on the sheet the year's compensi
/// as a figure, what it is against the year before in one sentence, the
/// receipt of a cassa's integrativo, the months of this year beside last year's,
/// three tiles and how far the year is from the limit of the regime. A year the
/// owner declared as one yearly figure has no months: the tiles read "—" and a
/// note stands where the bars would be. Every number is the engine's
/// ([PivaYearView]) or a rule of `piva_rules.dart`; the widgets draw them.
class PivaIncomeTab extends ConsumerWidget {
  const PivaIncomeTab({
    super.key,
    required this.profile,
    required this.view,
    required this.now,
  });

  /// What a test finds the pieces by.
  static const chartKey = Key('piva-income-chart');
  static const limitKey = Key('piva-income-limit');

  final PivaProfileData profile;
  final PivaYearView view;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final currency = ref.watch(currencyProvider);
    final year = view.year;
    final declared = view.declared;
    final cats = profile.incomeCategories;
    final fig = pivaFigure(currency, view.total);
    final limit = limitReading(view.total, year);
    final avg = view.average;
    final grey = t.soft.withValues(alpha: 0.72);
    final small = StrumentoText.detail.copyWith(color: t.soft, height: 1.4);

    final reading = StatsReading(
      label: '$pivaCompensi $year${declared ? ' · ${l10n.pivaDeclared}' : ''}',
      figure: view.hasData ? fig.whole : null,
      fraction: fig.cents,
      sign: fig.sign,
      currency: currency,
      caption: view.hasData
          ? _sentence(l10n, currency, view)
          : l10n.pivaNoIncome('$year'),
    );

    final months = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // the legend and the chart are one sentence to a screen reader; the bars
        // are not exposed
        Semantics(
          container: true,
          label: view.priorDeclared
              ? l10n.pivaDeclChartSemantics(
                  '$year',
                  currency.format(view.total),
                )
              : l10n.pivaChartSemantics(
                  '$year',
                  currency.format(view.total),
                  '${year - 1}',
                ),
          excludeSemantics: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 18,
                runSpacing: 4,
                children: [
                  PivaKey(color: t.ink, text: '$year'),
                  if (view.priorDeclared)
                    Text(
                      l10n.pivaDeclChartPriorNote('${year - 1}'),
                      style: small,
                    )
                  else
                    PivaKey(color: grey, text: '${year - 1}'),
                ],
              ),
              const SizedBox(height: 6),
              BarsChart(
                key: chartKey,
                values: view.months,
                previous: view.priorDeclared ? const [] : view.priorMonths,
                height: 172,
                letters: [
                  for (var m = 1; m <= 12; m++)
                    monthLetter(DateTime(year, m), locale),
                ],
              ),
            ],
          ),
        ),
      ],
    );

    return PivaPage(
      head: [PivaYearRuler(startYear: profile.startYear, now: now)],
      sheet: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          reading,
          if (!view.hasData) ...[
            const SizedBox(height: 10),
            Text(
              cats.isEmpty
                  ? l10n.pivaNoIncomeNoCategories
                  : l10n.pivaNoIncomeHint(cats.join(', ')),
              style: small,
            ),
          ] else ...[
            // A cassa that charges an integrativo: what the bank credited is not
            // all income, so say how it splits.
            if (view.carved) ...[
              const SizedBox(height: 18),
              PivaReceipt(
                rows: integrativoReceipt(
                  bank: view.gross,
                  toRemit: view.toRemit,
                  compensi: view.total,
                ),
                currency: currency,
                label: (r) => switch (r.kind) {
                  ReceiptKind.bank => l10n.pivaReconBank,
                  ReceiptKind.integrativo => l10n.pivaReconIntegrativo,
                  _ => pivaCompensi,
                },
              ),
            ],
            const SizedBox(height: 20),
            if (declared)
              Text(
                l10n.pivaDeclChartNote(
                  '$year',
                  currency.format(view.gross),
                  currency.format(view.total),
                ),
                style: small,
              )
            else
              months,
            const SizedBox(height: 14),
            StatTiles(
              tiles: [
                StatTile(
                  label: l10n.pivaTileAverage,
                  value: declared || avg == null
                      ? '—'
                      : wholeMoney(currency, avg),
                ),
                StatTile(label: l10n.pivaTilePayments, value: '${view.count}'),
                StatTile(
                  label: l10n.pivaTileBest,
                  value: !declared && view.best > 0
                      ? wholeMoney(currency, view.best)
                      : '—',
                ),
              ],
            ),
            const SizedBox(height: 22),
            PivaLimit(
              key: limitKey,
              title: l10n.pivaLimitTitle,
              status: limit.over
                  ? l10n.pivaLimitOver(
                      wholeMoney(currency, limit.remaining.toDouble()),
                    )
                  : l10n.pivaLimitLeft(
                      wholeMoney(currency, limit.remaining.toDouble()),
                    ),
              limitText: bareMoney(currency, limit.limit),
              fill: limit.fill,
              over: limit.over,
              note: l10n.pivaLimitNote(
                bareMoney(currency, limit.limit),
                bareMoney(currency, limit.exit),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The sentence under the figure: how the year stands against the one before
/// (`pctLine` decides which; this words it). `null` when the ledger does not
/// reach the year before and nothing says what it was.
String? _sentence(
  AppLocalizations l10n,
  NumberFormat currency,
  PivaYearView v,
) {
  final r = pctLine(
    pct: v.pct,
    running: v.currentMonth >= 0,
    noStretch: v.noStretch,
    noPrev: v.noPrev,
  );
  final prev = '${v.year - 1}';
  final article = percentElides(r.percent) ? 'yes' : 'no';
  final same = r.sameDate ? 'yes' : 'no';
  return switch (r.kind) {
    PctKind.up => l10n.pivaPctUp(r.percent, prev, article, same),
    PctKind.down => l10n.pivaPctDown(r.percent, prev, article, same),
    PctKind.flat => l10n.pivaPctFlat(prev, same),
    PctKind.fresh => l10n.pivaPctNew(prev),
    PctKind.priorDeclared => l10n.pivaDeclPrior(prev, currency.format(v.prior)),
    PctKind.none => null,
  };
}
