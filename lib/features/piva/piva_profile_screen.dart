import 'dart:convert';

import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/piva_form_rules.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/app_sheet.dart';
import 'package:budgetti/core/widgets/discard_guard.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:budgetti/core/widgets/instrument/sheet_handle.dart';
import 'package:budgetti/core/widgets/instrument/switch.dart';
import 'package:budgetti/core/widgets/instrument/tile.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/features/piva/piva_declared_screen.dart';
import 'package:budgetti/features/piva/piva_entry_sheet.dart';
import 'package:budgetti/features/piva/piva_format.dart';
import 'package:budgetti/features/piva/piva_parts.dart' show kPivaMargin;
import 'package:budgetti/models/piva.dart'
    show
        PivaProfileData,
        ProfileFormError,
        ProfileFormValues,
        coefficientFor,
        declaredFor,
        declaredFromForm,
        parseProfileForm;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// What a test finds on the screen by.
class PivaProfileKeys {
  PivaProfileKeys._();

  static const ateco = Key('piva-profile-ateco');
  static const coefficient = Key('piva-profile-coefficient');
  static const startYear = Key('piva-profile-start-year');
  static const startup = Key('piva-profile-startup');
  static Key fund(String fundType) => ValueKey('piva-profile-fund-$fundType');
  static const reduction = Key('piva-profile-reduction');
  static const fundYear = Key('piva-profile-fund-year');
  static const under35 = Key('piva-profile-under35');
  static const fundName = Key('piva-profile-fund-name');
  static const subjective = Key('piva-profile-subjective');
  static const integrative = Key('piva-profile-integrative');
  static const minSubjective = Key('piva-profile-min-subjective');
  static const minIntegrative = Key('piva-profile-min-integrative');
  static const declared = Key('piva-profile-declared');
  static const categories = Key('piva-profile-categories');
  static const save = Key('piva-profile-save');

  /// The switch of a category in its sheet.
  static Key category(String name) => ValueKey('piva-profile-category-$name');
  static Key categoryRow(String name) =>
      ValueKey('piva-profile-category-row-$name');

  /// The line that says which rule the form broke (one is drawn at a time).
  // ponytail: one key for every instance: the screen is never open twice, and
  // the tests and the scroll-into-view find the line by it.
  static final message = GlobalKey(debugLabel: 'piva-profile-message');
}

const _decimal = TextInputType.numberWithOptions(decimal: true);

/// *Il profilo* (`PartitaIVA.png`; `KitPartitaIVA.png`: *Con una cassa
/// professionale*, *Artigiani e commercianti*): the profile as a page of tiles,
/// each of which opens its own entry, a switch for the 5%, a four-way choice for
/// the fund, the fields that follow the fund, last year's income, the categories
/// that count and *Salva profilo*. [existing] null creates, a profile edits. The
/// rules live in `parseProfileForm` (`models/piva.dart`): the screen holds text,
/// asks it, and says the first error under the tile it is about, like the web
/// form (`PivaProfileForm.tsx`) it mirrors.
///
/// The form is seeded once from [existing] and never re-synced: a sync arriving
/// while the owner types must not wipe it. [now] is the clock, read once.
class PivaProfileScreen extends ConsumerStatefulWidget {
  const PivaProfileScreen({super.key, this.existing, this.now});

  final PivaProfileData? existing;
  final DateTime? now;

  @override
  ConsumerState<PivaProfileScreen> createState() => _PivaProfileScreenState();
}

/// Where a message about the form stands: under the group of tiles it is about.
enum _Group { top, fund, cassa, declared, categories }

class _PivaProfileScreenState extends ConsumerState<PivaProfileScreen> {
  // The text of each field, as an entry returned it.
  late String _ateco,
      _coefficient,
      _startYear,
      _fundName,
      _subjective,
      _integrative,
      _minSubjective,
      _minIntegrative,
      _fundYear,
      _declared;
  late bool _startup, _reduction, _under35;
  late String _fund;
  late final Set<String> _categories;

  /// The year the income field asks about: read once at open (a screen left open
  /// over New Year's Eve keeps asking about the same one), like the web's form.
  late final int _previousYear;
  late final DateTime _now;

  /// What the field held when the screen opened: a field still holding it is
  /// untouched, which is not the same as emptied (see `_save`).
  late final String _declared0;

  /// The last coefficient put in the field from the ATECO code: only a field
  /// still holding it (or empty) is overwritten, a hand-typed value never is.
  double? _prefilled;
  bool _saving = false;

  /// The first broken rule of the last Save: said under the group it is about,
  /// gone with the next edit.
  ProfileFormError? _issue;

  /// Everything the form holds, compared against the snapshot taken when the
  /// screen opened. Categories are sorted: the order they were ticked in is not a
  /// change.
  String get _snapshot => jsonEncode([
    _ateco,
    _coefficient,
    _startYear,
    _fundName,
    _subjective,
    _integrative,
    _minSubjective,
    _minIntegrative,
    _fundYear,
    _under35,
    _declared,
    _startup,
    _reduction,
    _fund,
    _categories.toList()..sort(),
  ]);
  late final String _openedWith;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _now = widget.now ?? DateTime.now();
    // Numbers go back into the fields in their shortest form, never with fixed
    // decimals: `parseAmount` reads a three-digit tail as thousands.
    String n(num? v) => v == null ? '' : pivaNumber(v);
    _ateco = e?.atecoCode ?? '';
    _coefficient = n(e?.coefficient);
    _startYear = e == null ? '' : '${e.startYear}';
    _fundName = e?.fundName ?? '';
    _subjective = n(e?.subjectiveRate);
    _integrative = n(e?.integrativeRate);
    _minSubjective = n(e?.minSubjective);
    _minIntegrative = n(e?.minIntegrative);
    _previousYear = _now.year - 1;
    _declared = n(e == null ? null : declaredFor(e, _previousYear));
    _declared0 = _declared;
    _startup = e?.startupRate ?? false;
    _reduction = e?.inpsReduction ?? false;
    _fundYear = e == null || e.fundYear == 0 ? '' : '${e.fundYear}';
    _under35 = e?.under35 ?? false;
    _fund = e?.fundType ?? 'gestione_separata';
    _categories = {...?e?.incomeCategories};
    _prefilled = e == null ? null : coefficientFor(e.atecoCode);
    _openedWith = _snapshot;
  }

  /// Every edit goes through here: the screen rebuilds (so `DiscardGuard` sees
  /// the new snapshot) and a message left over from the last save is gone.
  void _changed(VoidCallback edit) => setState(() {
    edit();
    _issue = null;
  });

  // ── The entries ─────────────────────────────────────────────────────────

  Future<void> _editAteco() async {
    final l10n = context.l10n;
    final typed = await showPivaEntry(
      context,
      title: l10n.pivaProfileAtecoLabel,
      initial: _ateco,
      hint: '62.01.00',
      keyboardType: _decimal,
      // A decimal keyboard on an Italian phone may offer only the comma.
      formatters: [
        FilteringTextInputFormatter.deny(',', replacementString: '.'),
      ],
      noteOf: (_) => l10n.pivaProfileAtecoNote,
    );
    if (typed == null || !mounted) return;
    _changed(() {
      _ateco = typed;
      final r = coefficientAfterAteco(
        code: typed,
        coefficient: _coefficient,
        prefilled: _prefilled,
      );
      if (r.fill != null) _coefficient = pivaNumber(r.fill!);
      _prefilled = r.prefilled;
    });
  }

  Future<void> _editCoefficient() async {
    final l10n = context.l10n;
    final group = coefficientFor(_ateco);
    final typed = await showPivaEntry(
      context,
      title: pivaCoefficient,
      initial: _coefficient,
      keyboardType: _decimal,
      noteOf: (t) => group == null
          // a code with no group: the coefficient is entered by hand
          ? (_ateco.trim().isEmpty ? null : l10n.pivaProfileNoGroup)
          : parseAmount(t) != group
          ? l10n.pivaProfileMinisterialGroup(pivaNumber(group))
          : null,
      suggestionOf: (t) => group != null && parseAmount(t) != group
          ? (label: l10n.pivaProfileUseIt, value: pivaNumber(group))
          : null,
    );
    if (typed == null || !mounted) return;
    _changed(() {
      _coefficient = typed;
      if (group != null && parseAmount(typed) == group) _prefilled = group;
    });
  }

  Future<void> _edit(
    String title,
    String current,
    void Function(String) set, {
    TextInputType? type,
    TextCapitalization capitalization = TextCapitalization.none,
    String? hint,
  }) async {
    final typed = await showPivaEntry(
      context,
      title: title,
      initial: current,
      keyboardType: type,
      capitalization: capitalization,
      hint: hint,
    );
    if (typed != null && mounted) _changed(() => set(typed));
  }

  /// Last year's income opens its own entry, the keypad of Aggiungi; what it
  /// answers is kept as the field's text.
  Future<void> _editDeclared() async {
    final profile = widget.existing;
    final txns = ref.read(pivaTransactionsProvider).value ?? const [];
    final typed = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => PivaDeclaredScreen(
          year: _previousYear,
          initial: _dotted(_declared),
          ledgerStart: ref.read(pivaLedgerStartProvider).value,
          // what the ledger says, not what the owner declared for the year
          // ponytail: from the profile as it opened (`existing`), like the rest
          // of the form; a sync that lands while this is open is not read.
          ledgerFigure: profile == null
              ? null
              : ledgerCompensi(profile, txns, _previousYear),
          cassa: _fund == 'cassa' || _fund == 'inarcassa',
        ),
      ),
    );
    // What came back unchanged leaves the field exactly as it was: a figure the
    // keypad could not hold (more decimals than it keeps) is not rewritten.
    if (typed != null && mounted && typed != _dotted(_declared)) {
      _changed(() => _declared = typed);
    }
  }

  Future<void> _editCategories(List<String> names) => showAppSheet<void>(
    context,
    isScrollControlled: true,
    builder: (_) => _CategoriesSheet(
      names: names,
      selected: _categories,
      onToggle: (name, on) =>
          _changed(() => on ? _categories.add(name) : _categories.remove(name)),
    ),
  );

  // ── Save ────────────────────────────────────────────────────────────────

  String _message(ProfileFormError error) {
    final l10n = context.l10n;
    return switch (error) {
      ProfileFormError.atecoCode => l10n.pivaProfileErrAteco,
      ProfileFormError.coefficient => l10n.pivaProfileErrCoefficient,
      ProfileFormError.startYear => l10n.pivaProfileErrStartYear,
      ProfileFormError.fundType => l10n.pivaProfileErrFund,
      ProfileFormError.subjectiveRate => l10n.pivaProfileErrSubjective,
      ProfileFormError.integrativeRate => l10n.pivaProfileErrIntegrative,
      ProfileFormError.minimums => l10n.pivaProfileErrMinimums,
      ProfileFormError.fundYear => l10n.pivaProfileErrFundYear,
      ProfileFormError.incomeCategories => l10n.pivaProfileErrCategories,
    };
  }

  _Group _groupOf(ProfileFormError error) => switch (error) {
    ProfileFormError.atecoCode ||
    ProfileFormError.coefficient ||
    ProfileFormError.startYear => _Group.top,
    ProfileFormError.fundType => _Group.fund,
    ProfileFormError.subjectiveRate ||
    ProfileFormError.integrativeRate ||
    ProfileFormError.minimums ||
    ProfileFormError.fundYear => _Group.cassa,
    ProfileFormError.incomeCategories => _Group.categories,
  };

  Future<void> _save() async {
    // The whole map goes out (a write replaces the object) with only last year's
    // entry changed by the field's rule. It is merged into the profile as it is
    // NOW, not as the screen opened on it: a sync may have brought an answer from
    // the web meanwhile, and writing the old map back with a newer `lastUpdated`
    // would drop it. An untouched field is not an emptied one: it carries the map
    // through as it is, so a figure the field could not hold (more decimals than
    // its text keeps) is not rewritten.
    // Held from the first tap, across the read: a second tap must not start a
    // second save.
    setState(() => _saving = true);
    final current = await ref
        .read(financeServiceProvider)
        .getPivaProfile()
        .catchError((_) => widget.existing);
    if (!mounted) return;
    final stored = current?.declaredIncome ?? const <String, double?>{};
    // ponytail: the entry is the keypad's, so what it holds is a readable,
    // non-negative figure and `invalid` cannot happen (a stored negative reads as
    // "from the ledger"); if it ever did, the stored map is kept as it is.
    final declared = _declared == _declared0
        ? null
        : declaredFromForm(stored, _previousYear, _declared);
    final parsed = parseProfileForm(
      ProfileFormValues(
        atecoCode: _ateco,
        coefficient: _coefficient,
        startYear: _startYear,
        startupRate: _startup,
        fundType: _fund,
        fundName: _fundName,
        subjectiveRate: _subjective,
        integrativeRate: _integrative,
        minSubjective: _minSubjective,
        minIntegrative: _minIntegrative,
        inpsReduction: _reduction,
        incomeCategories: _categories.toList(),
        declaredIncome: declared?.declaredIncome ?? stored,
        fundYear: _fundYear,
        under35: _under35,
      ),
      _now,
    );
    final error = parsed.error;
    if (error != null) {
      setState(() {
        _issue = error;
        _saving = false;
      });
      // The page scrolls and the message stands under the tile it is about, which
      // may be above the fold: bring it in.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final at = PivaProfileKeys.message.currentContext;
        if (at != null) {
          Scrollable.ensureVisible(
            at,
            alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
          );
        }
      });
      return;
    }
    setState(() => _issue = null);
    final navigator = Navigator.of(context);
    try {
      await ref.read(financeServiceProvider).savePivaProfile(parsed.profile!);
      // `_saving` stays set: the button must not take a second tap while the
      // screen slides away.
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

  // ── Drawing ─────────────────────────────────────────────────────────────

  /// A field's text as the keypad holds it: a dot, never the comma
  /// [pivaNumber] writes in Italian.
  String _dotted(String text) => text.trim().replaceAll(',', '.');

  /// "15%": a number with its sign, nothing for an empty field.
  String _pct(String text) => text.trim().isEmpty ? '' : '${text.trim()}%';

  /// "2.750 €": whole euros when it is whole, the cents otherwise.
  String _euro(NumberFormat currency, String text) {
    final v = parseAmount(text);
    if (v == null) return text.trim();
    return v == v.roundToDouble()
        ? wholeMoney(currency, v)
        : currency.format(v);
  }

  /// A tile that opens an entry. An empty field says [placeholder] in the soft
  /// colour; [flagged] outlines it while a message stands under its group.
  Widget _tile(
    Key key,
    String label,
    String value,
    VoidCallback onPressed, {
    String placeholder = '—',
    String? caption,
    bool flagged = false,
    double height = 66,
    double inset = 16,
  }) => InstrumentTile(
    key: key,
    label: label,
    value: value.isEmpty ? placeholder : value,
    // the board sets a filled value at 21 and an empty one at the value's own 16
    valueStyle: value.isEmpty
        ? null
        : StrumentoText.name.copyWith(fontWeight: FontWeight.w400, height: 1.1),
    placeholder: value.isEmpty,
    caption: caption,
    flagged: flagged,
    height: height,
    inset: inset,
    onSheet: true,
    onPressed: onPressed,
  );

  Widget _row(List<Widget> tiles, {List<int>? flex}) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      children: [
        for (var i = 0; i < tiles.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(flex: flex?[i] ?? 1, child: tiles[i]),
        ],
      ],
    ),
  );

  /// The message of the form when it is about [group].
  Widget _messageFor(_Group group) {
    final t = StrumentoTokens.of(context);
    final e = _issue;
    final text = e != null && _groupOf(e) == group ? _message(e) : null;
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Semantics(
        liveRegion: true,
        child: Text(
          text,
          key: PivaProfileKeys.message,
          style: StrumentoText.detail.copyWith(color: t.lampText),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final currency = ref.watch(currencyProvider);
    final symbols = NumberFormat.decimalPattern(locale).symbols;
    // Kept alive for the declared entry, which reads them when it opens.
    ref.watch(pivaTransactionsProvider);
    ref.watch(pivaLedgerStartProvider);
    final soft = StrumentoText.label.copyWith(color: t.soft, height: 1.4);

    // The live income categories plus the ones the profile already holds that no
    // longer exist (renamed, deleted), listed so a save does not drop them.
    // ponytail: lower-case compare, so an accented name sorts after "z"; swap in
    // a collator if a category ever starts with one.
    final names = <String>{
      for (final c in ref.watch(categoriesProvider).value ?? const [])
        if (c.type == 'income') c.name,
      ...?widget.existing?.incomeCategories,
    }.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    final ministerial = isMinisterial(_ateco, _coefficient);
    final topHeight = ministerial ? 84.0 : 66.0;
    final startup = startupLine(
      startYear: _startYear,
      fund: _fund,
      reduction: _reduction,
    );
    final cassa = _fund == 'cassa';
    final issue = _issue;
    final chosen = _categories.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    final declaredText = _dotted(_declared);

    Widget hairline() => ColoredBox(
      color: t.ink.withValues(alpha: 0.1),
      child: const SizedBox(height: 1, width: double.infinity),
    );

    Widget switchRow(
      Key key,
      String title,
      String? sub,
      bool value,
      ValueChanged<bool> onChanged,
    ) => Column(
      children: [
        // the whole row turns the switch, not only the groove
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(!value),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              key: key,
              children: [
                Expanded(
                  // the switch's label says all of it: the words are not a
                  // second node
                  child: ExcludeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: StrumentoText.value.copyWith(
                            color: t.ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (sub != null)
                          Text(
                            sub,
                            style: StrumentoText.label.copyWith(color: t.soft),
                          ),
                      ],
                    ),
                  ),
                ),
                InstrumentSwitch(
                  value: value,
                  onChanged: onChanged,
                  label: sub == null ? title : '$title, $sub',
                ),
              ],
            ),
          ),
        ),
        hairline(),
      ],
    );

    Widget pill(String fund) {
      final on = _fund == fund;
      return Expanded(
        child: Semantics(
          button: true,
          selected: on,
          label: pivaFundShort[fund],
          onTap: () => _changed(() => _fund = fund),
          excludeSemantics: true,
          child: Pressable(
            key: PivaProfileKeys.fund(fund),
            onPressed: () => _changed(() => _fund = fund),
            pressedScale: 0.97,
            // 48 to a finger, 44 painted
            builder: (context, pressed) => SizedBox(
              height: 48,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: on ? t.inverseFace : t.sheetTile,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Center(
                    child: Text(
                      pivaFundShort[fund]!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: StrumentoText.detail.copyWith(
                        fontWeight: FontWeight.w600,
                        color: on ? t.inverseText : t.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return DiscardGuard(
      isDirty: () => _snapshot != _openedWith,
      child: Scaffold(
        backgroundColor: t.body,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: InstrumentHeader(title: l10n.pivaProfileTitle),
              ),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.sheet,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                  ),
                  // a plain scroll view, not a lazy list: the page is short and the
                  // message of a refusal is scrolled to whichever end it stands at
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      kPivaMargin,
                      16,
                      kPivaMargin,
                      32 + MediaQuery.viewPaddingOf(context).bottom,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _row(
                          [
                            _tile(
                              PivaProfileKeys.ateco,
                              l10n.pivaProfileAtecoLabel,
                              _ateco,
                              _editAteco,
                              flagged: issue == ProfileFormError.atecoCode,
                              height: topHeight,
                              inset: 12,
                            ),
                            _tile(
                              PivaProfileKeys.coefficient,
                              pivaCoefficient,
                              _pct(_coefficient),
                              _editCoefficient,
                              caption: ministerial
                                  ? l10n.pivaProfileMinisterial
                                  : null,
                              flagged: issue == ProfileFormError.coefficient,
                              height: topHeight,
                              inset: 12,
                            ),
                            _tile(
                              PivaProfileKeys.startYear,
                              l10n.pivaProfileStartYearLabel,
                              _startYear,
                              () => _edit(
                                l10n.pivaProfileStartYearLabel,
                                _startYear,
                                (v) => _startYear = v,
                                type: TextInputType.number,
                                hint: '${_now.year}',
                              ),
                              flagged: issue == ProfileFormError.startYear,
                              height: topHeight,
                              inset: 12,
                            ),
                          ],
                          // "Coefficiente" at 13 needs 71 dp of the tile, the code at 21 needs 84:
                          // the board's 124 / 99 / 99 of 390, kept to the 384 of the phone
                          flex: const [7, 6, 6],
                        ),
                        _messageFor(_Group.top),
                        const SizedBox(height: 12),
                        switchRow(
                          PivaProfileKeys.startup,
                          l10n.pivaProfileStartupRate,
                          // off: no year is promised
                          !_startup
                              ? null
                              : switch (startup.kind) {
                                  StartupLine.until =>
                                    l10n.pivaProfileStartupUntil(
                                      '${startup.year}',
                                    ),
                                  StartupLine.reduced =>
                                    l10n.pivaProfileStartupReduced,
                                },
                          _startup,
                          (v) => _changed(() => _startup = v),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 14, bottom: 8),
                          child: Text(
                            l10n.pivaProfileFundLabel,
                            style: StrumentoText.label.copyWith(color: t.soft),
                          ),
                        ),
                        Row(
                          children: [
                            pill('gestione_separata'),
                            const SizedBox(width: 8),
                            pill('artigiani'),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            pill('commercianti'),
                            const SizedBox(width: 8),
                            pill('inarcassa'),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(children: [pill('cassa')]),
                        _messageFor(_Group.fund),
                        if (_fund == 'artigiani' ||
                            _fund == 'commercianti') ...[
                          const SizedBox(height: 6),
                          switchRow(
                            PivaProfileKeys.reduction,
                            pivaInpsReduction,
                            null,
                            _reduction,
                            (v) => _changed(() => _reduction = v),
                          ),
                        ],
                        if (_fund == 'inarcassa') ...[
                          _row([
                            _tile(
                              PivaProfileKeys.fundYear,
                              l10n.pivaFundYear,
                              _fundYear,
                              () => _edit(
                                l10n.pivaFundYear,
                                _fundYear,
                                (v) => _fundYear = v,
                                type: TextInputType.number,
                              ),
                              placeholder: l10n.pivaProfileOptional,
                              flagged: issue == ProfileFormError.fundYear,
                            ),
                          ]),
                          _messageFor(_Group.cassa),
                          const SizedBox(height: 6),
                          switchRow(
                            PivaProfileKeys.under35,
                            l10n.pivaUnder35,
                            l10n.pivaUnder35Note,
                            _under35,
                            (v) => _changed(() => _under35 = v),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              '${l10n.pivaInarcassaNote} ${l10n.pivaProfileIntegrativoNote}',
                              style: soft,
                            ),
                          ),
                        ],
                        // Off the tree, not out of the state: the fields keep their
                        // text, so going back to `cassa` finds it.
                        if (cassa) ...[
                          _row([
                            _tile(
                              PivaProfileKeys.fundName,
                              l10n.pivaProfileFundNameLabel,
                              _fundName,
                              () => _edit(
                                l10n.pivaProfileFundNameLabel,
                                _fundName,
                                (v) => _fundName = v,
                                capitalization: TextCapitalization.words,
                                hint: l10n.pivaProfileOptional,
                              ),
                              placeholder: l10n.pivaProfileOptional,
                            ),
                            _tile(
                              PivaProfileKeys.subjective,
                              pivaSubjective,
                              _pct(_subjective),
                              () => _edit(
                                pivaSubjective,
                                _subjective,
                                (v) => _subjective = v,
                                type: _decimal,
                              ),
                              flagged: issue == ProfileFormError.subjectiveRate,
                            ),
                          ]),
                          _row([
                            _tile(
                              PivaProfileKeys.integrative,
                              pivaIntegrative,
                              _pct(_integrative),
                              () => _edit(
                                pivaIntegrative,
                                _integrative,
                                (v) => _integrative = v,
                                type: _decimal,
                              ),
                              flagged:
                                  issue == ProfileFormError.integrativeRate,
                            ),
                            _tile(
                              PivaProfileKeys.minSubjective,
                              pivaMinSubjective,
                              _euro(currency, _minSubjective),
                              () => _edit(
                                pivaMinSubjective,
                                _minSubjective,
                                (v) => _minSubjective = v,
                                type: _decimal,
                              ),
                              flagged: issue == ProfileFormError.minimums,
                            ),
                          ]),
                          _row([
                            _tile(
                              PivaProfileKeys.minIntegrative,
                              pivaMinIntegrative,
                              _euro(currency, _minIntegrative),
                              () => _edit(
                                pivaMinIntegrative,
                                _minIntegrative,
                                (v) => _minIntegrative = v,
                                type: _decimal,
                              ),
                              flagged: issue == ProfileFormError.minimums,
                            ),
                            const SizedBox.shrink(),
                          ]),
                          _messageFor(_Group.cassa),
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(
                              l10n.pivaProfileIntegrativoNote,
                              style: soft,
                            ),
                          ),
                        ],
                        _row([
                          _tile(
                            PivaProfileKeys.declared,
                            l10n.pivaDeclFieldLabel('$_previousYear'),
                            entryFigure(
                                  declaredText,
                                  group: symbols.GROUP_SEP,
                                  decimal: symbols.DECIMAL_SEP,
                                ) ??
                                '',
                            _editDeclared,
                            placeholder: l10n.pivaDeclFromLedger,
                          ),
                        ]),
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            cassa || _fund == 'inarcassa'
                                ? l10n.pivaDeclFieldNoteCassa
                                : l10n.pivaDeclFieldNote,
                            style: soft,
                          ),
                        ),
                        _messageFor(_Group.declared),
                        const SizedBox(height: 10),
                        _NavRow(
                          key: PivaProfileKeys.categories,
                          title: l10n.pivaProfileCategories,
                          sub: chosen.isEmpty
                              ? l10n.pivaProfileNoneChosen
                              : chosen.join(', '),
                          onPressed: () => _editCategories(names),
                        ),
                        _messageFor(_Group.categories),
                        const SizedBox(height: 18),
                        BarButton(
                          key: PivaProfileKeys.save,
                          label: l10n.pivaProfileSave,
                          wide: true,
                          busy: _saving,
                          onPressed: _saving ? null : _save,
                        ),
                      ],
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

/// A row that opens something: a title, a line under it and a chevron.
class _NavRow extends StatelessWidget {
  const _NavRow({
    super.key,
    required this.title,
    required this.sub,
    required this.onPressed,
  });

  final String title, sub;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Semantics(
      button: true,
      label: '$title, $sub',
      onTap: onPressed,
      excludeSemantics: true,
      child: Pressable(
        onPressed: onPressed,
        pressedScale: 0.99,
        builder: (context, pressed) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: StrumentoText.value.copyWith(
                        color: t.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: StrumentoText.label.copyWith(color: t.soft),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, size: 22, color: t.soft),
            ],
          ),
        ),
      ),
    );
  }
}

/// *Categorie che contano come incassi*: the owner's income categories, a switch
/// each. A switch writes to the profile screen as it is turned, so a sheet let go
/// keeps what was chosen.
class _CategoriesSheet extends StatefulWidget {
  const _CategoriesSheet({
    required this.names,
    required this.selected,
    required this.onToggle,
  });

  final List<String> names;
  final Set<String> selected;
  final void Function(String name, bool on) onToggle;

  @override
  State<_CategoriesSheet> createState() => _CategoriesSheetState();
}

class _CategoriesSheetState extends State<_CategoriesSheet> {
  late final Set<String> _on = {...widget.selected};

  void _toggle(String name, bool on) {
    setState(() => on ? _on.add(name) : _on.remove(name));
    widget.onToggle(name, on);
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(22, 0, 22, sheetBottomPadding(context)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          const SizedBox(height: 18),
          Text(
            l10n.pivaProfileIncomeCategoriesLabel,
            style: StrumentoText.name.copyWith(
              color: t.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          if (widget.names.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                l10n.pivaProfileNoIncomeCategories,
                style: StrumentoText.detail.copyWith(color: t.soft),
              ),
            ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final name in widget.names) ...[
                  // the whole row turns the switch, as in the profile's own rows
                  GestureDetector(
                    key: PivaProfileKeys.categoryRow(name),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _toggle(name, !_on.contains(name)),
                    child: Row(
                      children: [
                        Expanded(
                          child: ExcludeSemantics(
                            child: Text(
                              name,
                              style: StrumentoText.text.copyWith(
                                color: t.ink,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        InstrumentSwitch(
                          key: PivaProfileKeys.category(name),
                          value: _on.contains(name),
                          label: name,
                          onChanged: (v) => _toggle(name, v),
                        ),
                      ],
                    ),
                  ),
                  ColoredBox(
                    color: t.ink.withValues(alpha: 0.1),
                    child: const SizedBox(height: 1, width: double.infinity),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          BarButton(
            label: l10n.addDone,
            wide: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
