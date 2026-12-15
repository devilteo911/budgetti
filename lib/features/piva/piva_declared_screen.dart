import 'package:budgetti/core/add_rules.dart' show pressAmountKey;
import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/piva_form_rules.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/discard_guard.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/keypad.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/features/piva/piva_format.dart';
import 'package:budgetti/features/piva/piva_parts.dart';
import 'package:budgetti/models/piva.dart'
    show PivaProfileData, declaredFromForm;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// What a test finds on the screen by.
class PivaDeclaredKeys {
  PivaDeclaredKeys._();

  /// The caption under the figure: the note, or what to correct.
  static const caption = Key('piva-declared-caption');
}

/// *L'anno prima* (`KitPartitaIVA.png`, *Scrivere l'anno prima*): what was
/// collected in the year the ledger does not cover, typed on the keypad of
/// Aggiungi. The caption says what the ledger itself knows of that year; *Dal
/// registro* in the keypad's extra slot answers "read it from the ledger", *Salva*
/// the figure.
///
/// It is the profile's *Incassato nel* tile, and the missing-year card's amber
/// button. Reached from the profile ([writeTo] null) it only types: it answers the
/// text on *Salva* (`''` on *Dal registro*) and the profile keeps it with the rest
/// of the form. Reached from the card, [writeTo] is the profile it writes the
/// answer into (`writeDeclared`, *Dal registro* being an explicit "from the
/// ledger"); a write that fails says so in a toast and the screen stays.
class PivaDeclaredScreen extends ConsumerStatefulWidget {
  const PivaDeclaredScreen({
    super.key,
    required this.year,
    required this.initial,
    required this.ledgerStart,
    required this.ledgerFigure,
    this.cassa = false,
    this.writeTo,
  });

  /// The year asked about.
  final int year;

  /// The figure as the keypad holds it (a dot), empty for none.
  final String initial;

  /// The first transaction of the ledger, null when it has none.
  final DateTime? ledgerStart;

  /// What the ledger says for [year] (the compensi), null when there is no
  /// profile to read it with.
  final double? ledgerFigure;

  /// A cassa's gross includes the contributo integrativo: the caption says so.
  final bool cassa;

  final PivaProfileData? writeTo;

  @override
  ConsumerState<PivaDeclaredScreen> createState() => _PivaDeclaredScreenState();
}

class _PivaDeclaredScreenState extends ConsumerState<PivaDeclaredScreen> {
  late String _typed = widget.initial;
  bool _saving = false;

  /// The figure asked for and not given: said where the caption is.
  bool _refused = false;

  void _key(String key) => setState(() {
    _typed = pressAmountKey(_typed, key);
    _refused = false;
  });

  /// [text] null is "from the ledger".
  Future<void> _answer(String? text) async {
    final navigator = Navigator.of(context);
    final profile = widget.writeTo;
    if (profile == null) {
      navigator.pop(text ?? '');
      return;
    }
    if (text != null && text.isEmpty) {
      setState(() => _refused = true);
      return;
    }
    setState(() => _saving = true);
    try {
      await writeDeclared(ref, profile, widget.year, text);
      navigator.pop();
    } catch (e, st) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          instrumentToast(
            context,
            context.l10n.pivaProfileSaveError(errorText(context, e, st)),
          ),
        );
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final currency = ref.watch(currencyProvider);
    final symbols = NumberFormat.decimalPattern(locale).symbols;
    final year = widget.year;

    final note = declaredNote(
      ledgerStart: widget.ledgerStart,
      figure: widget.ledgerFigure,
    );
    final ledger = switch (note.kind) {
      DeclaredNote.start => l10n.pivaDeclEntryStart(
        pivaDay(note.start!, locale, year: true),
        '$year',
        wholeMoney(currency, note.figure!),
      ),
      DeclaredNote.startOnly => l10n.pivaDeclEntryStartOnly(
        pivaDay(note.start!, locale, year: true),
      ),
      DeclaredNote.empty => l10n.pivaDeclEntryEmpty,
    };
    final caption = _refused
        ? l10n.pivaDeclFieldError('$year')
        : '${l10n.pivaDeclEntryGross(widget.cassa ? 'yes' : 'no')} $ledger';

    return DiscardGuard(
      isDirty: () => _typed != widget.initial,
      child: Scaffold(
        backgroundColor: t.body,
        body: SafeArea(
          // ponytail: no scroll — header, display and keypad are about 530 dp,
          // so only a phone under 540 dp tall would need one.
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InstrumentHeader(title: l10n.pivaDeclEntryTitle, close: true),
                InstrumentDisplay(
                  label: l10n.pivaDeclEntryLabel('$year'),
                  lamp: true,
                  figure: entryFigure(
                    _typed,
                    group: symbols.GROUP_SEP,
                    decimal: symbols.DECIMAL_SEP,
                  ),
                  unit: currency.currencySymbol,
                  figureStyle: pivaDisplayFigure,
                  figureGap: 30,
                  editing: true,
                  caption: caption,
                  captionAlert: _refused,
                ),
                const Spacer(),
                Keypad(
                  decimal: symbols.DECIMAL_SEP,
                  onKey: _key,
                  onScan: _saving ? null : () => _answer(null),
                  scanText: l10n.pivaDeclFromLedger,
                  scanLabel: l10n.pivaDeclFromLedger,
                  onSave: _saving ? null : () => _answer(_typed),
                  saveLabel: l10n.commonSave,
                  backLabel: l10n.addBackspace,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The card's answer, written: [text] (null: "from the ledger") for [year] on top
/// of what the profile holds as it is NOW — the whole map goes out, a PocketBase
/// write replaces the json object, and a sync may have brought another year's
/// answer while the screen was open.
/// [fallback] is the profile the screen was opened on, used when the read fails.
Future<void> writeDeclared(
  WidgetRef ref,
  PivaProfileData fallback,
  int year,
  String? text,
) async {
  final finance = ref.read(financeServiceProvider);
  final current = await finance.getPivaProfile().catchError((_) => fallback);
  final profile = current ?? fallback;
  final Map<String, double?>? declared;
  if (text == null) {
    declared = {...profile.declaredIncome, '$year': null};
  } else {
    // ponytail: the text is the keypad's, never negative or unreadable, so
    // `invalid` cannot happen; the `!` would be caught as a failed save.
    declared = declaredFromForm(
      profile.declaredIncome,
      year,
      text,
    ).declaredIncome;
  }
  await finance.savePivaProfile(profileInputOf(profile, declared!));
}
