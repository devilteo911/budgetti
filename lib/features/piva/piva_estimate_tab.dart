import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/piva_rules.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/features/piva/piva_format.dart';
import 'package:budgetti/features/piva/piva_parts.dart';
import 'package:budgetti/features/piva/piva_view.dart';
import 'package:budgetti/features/stats/widgets/stats_parts.dart';
import 'package:budgetti/models/piva.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// *Stima*: what the year's compensi leave the owner, as a figure, a stacked bar
/// (what stays, the contributions, the tax) and the tax worked out line by line.
/// Nothing is computed here: the figures are [PivaYearView.estimate] and the
/// lines are `taxReceipt`.
///
/// When the ledger does not cover last year and the profile holds no answer for
/// it ([askYear], `askDeclaredIncome`), the saldo and the acconti rest on a
/// figure nobody gave: a card asks for it where the year ruler would be, and the
/// estimate is drawn grey and called provisional. "Scrivi l'incasso" opens the
/// profile sheet on that field; "Usa il registro" saves `null` for the year
/// ("derive it from the ledger"). (`DeclaredBanner` in `web/src/components/Piva.tsx`)
class PivaEstimateTab extends ConsumerStatefulWidget {
  const PivaEstimateTab({
    super.key,
    required this.profile,
    required this.view,
    required this.now,
    required this.askYear,
    required this.ledgerStart,
    required this.onWrite,
  });

  final PivaProfileData profile;
  final PivaYearView view;
  final DateTime now;

  /// The year whose income is missing, null when none is.
  final int? askYear;

  /// The ledger's first transaction; null = it has none yet.
  final DateTime? ledgerStart;

  /// Opens the profile sheet on the declared-income field.
  final VoidCallback onWrite;

  @override
  ConsumerState<PivaEstimateTab> createState() => _PivaEstimateTabState();
}

class _PivaEstimateTabState extends ConsumerState<PivaEstimateTab> {
  /// The write is in flight: both buttons wait.
  bool _busy = false;

  /// Saves `{'<year>': null}` on top of the declared years the profile already
  /// holds: a PocketBase write replaces the whole json object, so it goes out
  /// whole. `widget.profile` is the live row (the screen rebuilds on every
  /// emission of its stream), so a sync's answer is already in it.
  Future<void> _useLedger(int year) async {
    final p = widget.profile;
    setState(() => _busy = true);
    try {
      await ref
          .read(financeServiceProvider)
          .savePivaProfile(_inputOf(p, {...p.declaredIncome, '$year': null}));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        instrumentToast(
          context,
          context.l10n.pivaProfileSaveError(errorText(context, e)),
        ),
      );
    } finally {
      // On success the profile stream takes the card away; if it does not (yet),
      // the buttons must not stay dead.
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final currency = ref.watch(currencyProvider);
    final profile = widget.profile;
    final view = widget.view;
    final year = view.year;
    final e = view.estimate;
    final ask = widget.askYear;
    // The card is about this year's estimate, the one that rests on last year.
    final provisional = ask != null && year == ask + 1;
    final fig = pivaFigure(currency, e.net);
    final stack = netStack(e);
    final fund = profile.fundName.isNotEmpty
        ? profile.fundName
        : pivaFundLabels[profile.fundType];
    final small = StrumentoText.detail.copyWith(color: t.soft, height: 1.4);

    Widget head() {
      if (!provisional) {
        return PivaYearRuler(startYear: profile.startYear, now: widget.now);
      }
      final start = widget.ledgerStart;
      final txns = ref.watch(pivaTransactionsProvider).value ?? const [];
      return Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        child: PivaMissingCard(
          label: l10n.pivaDeclBannerLabel,
          title: l10n.pivaDeclBannerTitle('$ask'),
          body: start == null
              ? l10n.pivaDeclBannerEmpty('$ask', '$year')
              : l10n.pivaDeclBannerStart(
                  pivaDay(start, locale, year: true),
                  '$ask',
                  '$year',
                ),
          primary: l10n.pivaDeclWrite('$ask'),
          onPrimary: widget.onWrite,
          secondary: l10n.pivaDeclUseLedger(
            wholeMoney(currency, compensiForYear(profile, txns, ask)),
          ),
          onSecondary: () => _useLedger(ask),
          busy: _busy,
        ),
      );
    }

    return PivaPage(
      head: [head()],
      sheet: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StatsReading(
            label: provisional
                ? l10n.pivaNetProvisional('$year')
                : l10n.pivaNetEstimated('$year'),
            figure: fig.whole,
            fraction: fig.cents,
            sign: fig.sign,
            currency: currency,
            muted: provisional,
            caption: stack?.keptPercent == null
                ? null
                : l10n.pivaKeepPct(
                    stack!.keptPercent!,
                    percentElides(stack.keptPercent!) ? 'yes' : 'no',
                  ),
          ),
          if (stack != null) ...[
            const SizedBox(height: 18),
            PivaStack(
              stack: stack,
              muted: provisional,
              currency: currency,
              names: [
                l10n.pivaStay,
                fund == null ? pivaContributions : '$pivaContributions, $fund',
                pivaFlatTax,
              ],
            ),
          ],
          const SizedBox(height: 22),
          Text(l10n.pivaStepTitle, style: statsSectionStyle(t)),
          const SizedBox(height: 8),
          PivaReceipt(
            rows: taxReceipt(
              e,
              coefficient: profile.coefficient,
              ratePct: view.ratePct,
            ),
            currency: currency,
            label: (r) => switch (r.kind) {
              ReceiptKind.compensi =>
                '$pivaCompensi${view.declared ? ' · ${l10n.pivaDeclared}' : ''}',
              ReceiptKind.gross =>
                '${pivaNumber(r.percent!)}%, $pivaGrossIncome',
              ReceiptKind.contributions => pivaContributionsPaidIn(year),
              ReceiptKind.taxable => pivaTaxable,
              ReceiptKind.tax => '${pivaNumber(r.percent!)}%, $pivaTaxLine',
              _ => '',
            },
          ),
          const SizedBox(height: 14),
          Text(
            view.declared
                ? l10n.pivaDeclEstimateFoot('$year')
                : l10n.pivaEstimateFoot,
            style: small,
          ),
        ],
      ),
    );
  }
}

/// [p] as the input the write takes, with [declaredIncome] in place of its own:
/// every other field exactly as it is.
PivaProfileInput _inputOf(
  PivaProfileData p,
  Map<String, double?> declaredIncome,
) => PivaProfileInput(
  atecoCode: p.atecoCode,
  coefficient: p.coefficient,
  startYear: p.startYear,
  startupRate: p.startupRate,
  fundType: p.fundType,
  fundName: p.fundName,
  subjectiveRate: p.subjectiveRate,
  integrativeRate: p.integrativeRate,
  minSubjective: p.minSubjective,
  minIntegrative: p.minIntegrative,
  inpsReduction: p.inpsReduction,
  incomeCategories: p.incomeCategories,
  declaredIncome: declaredIncome,
);
