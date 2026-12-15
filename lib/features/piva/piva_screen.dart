import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/app_sheet.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/core/widgets/instrument/segments.dart';
import 'package:budgetti/core/piva_rules.dart';
import 'package:budgetti/features/piva/piva_calendar.dart';
import 'package:budgetti/features/piva/piva_deadlines_tab.dart';
import 'package:budgetti/features/piva/piva_estimate_tab.dart';
import 'package:budgetti/features/piva/piva_format.dart';
import 'package:budgetti/features/piva/piva_income_tab.dart';
import 'package:budgetti/features/piva/piva_parts.dart';
import 'package:budgetti/features/piva/piva_profile_sheet.dart';
import 'package:budgetti/features/piva/piva_view.dart';
import 'package:budgetti/models/piva.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The tabs of the screen.
enum PivaTab { deadlines, income, estimate }

/// The keys of the screen, for the tests that follow a tap.
class PivaKeys {
  PivaKeys._();

  static const edit = Key('piva-edit-profile');
  static const setUp = Key('piva-set-up');
}

/// Partita IVA (the *Partita IVA* board): a head with the pencil that edits the
/// profile ([PivaProfileSheet]), the three tabs *Scadenze* / *Compensi* / *Stima*
/// and the tab's own page. The figures are the web's, to the cent: they come out
/// of the same engine (`models/piva.dart`), derived once per change of the data
/// in [pivaViewProvider]. Without a profile the screen is one question and the
/// button that opens the sheet.
class PivaScreen extends ConsumerStatefulWidget {
  const PivaScreen({super.key, this.now});

  /// Today, for a test; the clock otherwise.
  final DateTime? now;

  @override
  ConsumerState<PivaScreen> createState() => _PivaScreenState();
}

class _PivaScreenState extends ConsumerState<PivaScreen> {
  PivaTab _tab = PivaTab.deadlines;

  void _openProfileSheet({
    PivaProfileData? existing,
    bool focusDeclared = false,
  }) {
    showAppSheet(
      context,
      isScrollControlled: true,
      builder: (_) =>
          PivaProfileSheet(existing: existing, focusDeclared: focusDeclared),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final viewAsync = ref.watch(pivaViewProvider(ref.watch(pivaYearProvider)));
    final profile = ref.watch(pivaProfileProvider).value;
    final now = widget.now ?? DateTime.now();
    final ready = viewAsync.value != null && profile != null;

    Widget body() {
      final view = viewAsync.value;
      if (viewAsync.hasError && view == null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              l10n.txError(
                errorText(context, viewAsync.error!, viewAsync.stackTrace),
              ),
              textAlign: TextAlign.center,
              style: StrumentoText.detail.copyWith(color: t.lampText),
            ),
          ),
        );
      }
      if (!viewAsync.hasValue) {
        return const Center(child: CircularProgressIndicator());
      }
      if (view == null || profile == null) {
        return _NoProfile(now: now, onSetUp: () => _openProfileSheet());
      }
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: InstrumentSegments<PivaTab>(
              options: [
                (value: PivaTab.deadlines, label: l10n.pivaDlTitle),
                (value: PivaTab.income, label: pivaCompensi),
                (value: PivaTab.estimate, label: l10n.pivaTabEstimate),
              ],
              value: _tab,
              onChanged: (v) => setState(() => _tab = v),
            ),
          ),
          Expanded(
            child: switch (_tab) {
              PivaTab.deadlines => _Deadlines(profile: profile, now: now),
              PivaTab.income => PivaIncomeTab(
                profile: profile,
                view: view,
                now: now,
              ),
              PivaTab.estimate => _Estimate(
                profile: profile,
                view: view,
                now: now,
                onWrite: () =>
                    _openProfileSheet(existing: profile, focusDeclared: true),
              ),
            },
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: t.body,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: InstrumentHeader(
                title: l10n.pivaTitle,
                trailing: ready
                    ? RoundKey(
                        key: PivaKeys.edit,
                        icon: Icons.edit_outlined,
                        label: l10n.pivaProfileEdit,
                        size: 36,
                        tone: RoundKeyTone.light,
                        onPressed: () => _openProfileSheet(existing: profile),
                      )
                    : null,
              ),
            ),
            Expanded(child: body()),
          ],
        ),
      ),
    );
  }
}

/// *Scadenze*: the calendar needs the payments and the ledger too, which the
/// year view already waited for, so by now they have a value.
class _Deadlines extends ConsumerWidget {
  const _Deadlines({required this.profile, required this.now});

  final PivaProfileData profile;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PivaDeadlinesTab(
    calendar: PivaCalendar(
      profile: profile,
      payments: ref.watch(pivaPaymentsProvider).value ?? const [],
      txns: ref.watch(pivaTransactionsProvider).value ?? const [],
      now: now,
    ),
  );
}

/// *Stima*, with the ledger's start read once the ledger has answered: a start
/// still loading is not "no start" (`hasValue` is true for a `null` start too,
/// the empty ledger).
class _Estimate extends ConsumerWidget {
  const _Estimate({
    required this.profile,
    required this.view,
    required this.now,
    required this.onWrite,
  });

  final PivaProfileData profile;
  final PivaYearView view;
  final DateTime now;
  final VoidCallback onWrite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final start = ref.watch(pivaLedgerStartProvider);
    return PivaEstimateTab(
      profile: profile,
      view: view,
      now: now,
      askYear: start.hasValue
          ? askDeclaredIncome(profile, start.value, now)
          : null,
      ledgerStart: start.value,
      onWrite: onWrite,
    );
  }
}

/// No profile yet: the display of *Prossima scadenza* dimmed (dashes, the lamp
/// out, a ruler with no mark) over the one question the sheet asks, and the
/// button that opens the profile sheet at its foot.
class _NoProfile extends StatelessWidget {
  const _NoProfile({required this.now, required this.onSetUp});

  final DateTime now;
  final VoidCallback onSetUp;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final ruler = dayRuler(null, now);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
          child: InstrumentDisplay(
            label: l10n.pivaDlNext,
            unit: '€',
            figureStyle: StrumentoText.figureHero,
            footer: PivaDayRuler(
              // no mark at all: not even today
              ruler: (
                month: ruler.month,
                days: ruler.days,
                today: null,
                due: null,
                dueLit: false,
                showFirst: false,
                showLast: false,
              ),
              todayLabel: l10n.pivaRulerToday,
              locale: locale,
            ),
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
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                kPivaMargin,
                20,
                kPivaMargin,
                24 + MediaQuery.viewPaddingOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.pivaEmptyTitle,
                    style: StrumentoText.name.copyWith(
                      color: t.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.pivaEmptyHint,
                    style: StrumentoText.text.copyWith(
                      color: t.soft,
                      height: 1.6,
                    ),
                  ),
                  const Spacer(),
                  BarButton(
                    key: PivaKeys.setUp,
                    label: l10n.pivaProfileSetUp,
                    wide: true,
                    onPressed: onSetUp,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
