import 'dart:math' as math;

import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/plan_rules.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/discard_guard.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/choice_sheet.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/core/widgets/instrument/row.dart';
import 'package:budgetti/core/widgets/instrument/switch.dart';
import 'package:budgetti/core/widgets/instrument/tile.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/features/transactions/widgets/add_panels.dart'
    show reimburseTitle;
import 'package:budgetti/features/transactions/widgets/add_parts.dart'
    show DescriptionTile;
import 'package:budgetti/models/account.dart';
import 'package:budgetti/models/category.dart';
import 'package:budgetti/models/installment.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// The keys of the plan screen, for the tests that follow a tap to the service.
class PlanKeys {
  PlanKeys._();

  static const description = Key('plan-description');
  static const total = Key('plan-total');
  static const count = Key('plan-count');
  static const minus = Key('plan-minus');
  static const plus = Key('plan-plus');
  static const date = Key('plan-date');
  static const category = Key('plan-category');
  static const account = Key('plan-account');
  static const save = Key('plan-save');
  static const attach = Key('plan-attach');
  static const down = Key('plan-down');
  static const byHand = Key('plan-by-hand');
  static const gap = Key('plan-gap');
  static Key rateDate(int i) => ValueKey('plan-rate-date-$i');
  static Key rateAmount(int i) => ValueKey('plan-rate-amount-$i');

  /// The dashed mark of the notice: a rate due with no movement.
  static const missingMark = Key('plan-missing-mark');
  static Key linked(String txId) => ValueKey('plan-linked-$txId');
  static Key unlink(String txId) => ValueKey('plan-unlink-$txId');
}

/// One rate typed by hand: its day and the field of its amount.
class _HandRate {
  _HandRate(this.date, String amount)
    : amount = TextEditingController(text: amount);

  DateTime date;
  final TextEditingController amount;
  final focus = FocusNode();
  String? error;

  void dispose() {
    amount.dispose();
    focus.dispose();
  }
}

/// *Nuovo piano* and *Modifica piano*: a plan is four things (what for, how much
/// in all, how many rates, the day of the first) and three optional ones (a down
/// payment, the category and the account the rates are charged to); everything
/// else about it is derived from them. *Rate a mano* gives each rate its own day
/// and amount, which must add up to the total less the down payment. A new plan
/// shows its rate as it is typed; an existing one lists the payments tied to it,
/// to link and unlink.
class PlanScreen extends ConsumerStatefulWidget {
  const PlanScreen({super.key, this.existing, this.now});

  final Installment? existing;

  /// Today, for the tests; the clock otherwise.
  final DateTime? now;

  @override
  ConsumerState<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends ConsumerState<PlanScreen> {
  final _description = TextEditingController();
  final _total = TextEditingController();
  final _count = TextEditingController();
  final _down = TextEditingController();
  final _descriptionFocus = FocusNode();
  final _totalFocus = FocusNode();
  final _countFocus = FocusNode();
  final _downFocus = FocusNode();
  bool _byHand = false;

  /// The rates typed by hand. Never shortened while the screen is open: only the
  /// first [_rowCount] show, so a count retyped digit by digit loses nothing.
  final List<_HandRate> _rows = [];
  late DateTime _start;
  String? _category;
  String? _accountId;
  bool _saving = false;
  String? _nameError;
  String? _totalError;
  String? _countError;
  String? _downError;

  /// A save refused because the rates do not add up: the line says it in the
  /// lamp colour.
  bool _gapRefused = false;
  late (String, String, String, DateTime, String?, String?, String, String)
  _openedWith;
  bool _loadedText = false;

  bool get _editing => widget.existing != null;

  /// The board draws them 58 high; Geist's line heights need 66 for a label and a value.
  static const _tileHeight = 66.0;
  DateTime get _today => widget.now ?? DateTime.now();

  /// What the form holds, to tell an edited one from the one that was opened
  /// (records compare by value).
  (String, String, String, DateTime, String?, String?, String, String)
  get _snapshot => (
    _description.text,
    _total.text,
    _count.text,
    _start,
    _category,
    _accountId,
    _down.text,
    _byHand
        ? [for (final r in _shownRows) '${r.date} ${r.amount.text}'].join(';')
        : '',
  );

  int get _rowCount =>
      (int.tryParse(_count.text.trim()) ?? 0).clamp(0, maxRates);

  List<_HandRate> get _shownRows => _rows.take(_rowCount).toList();

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _description.text = e?.description ?? '';
    _count.text = e?.installmentCount.toString() ?? '';
    _start = DateUtils.dateOnly(e?.startDate ?? _today);
    _category = e?.category;
    _accountId = e?.accountId;
    _byHand = e?.isCustom ?? false;
    for (final f in [_descriptionFocus, _totalFocus, _countFocus, _downFocus]) {
      f.addListener(() => setState(() {}));
    }
    // The total is written once the locale is known (didChangeDependencies);
    // the snapshot waits for it.
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadedText) return;
    _loadedText = true;
    final e = widget.existing;
    if (e != null) {
      // "2.299,20" as the board has it: parseAmount reads it back.
      _total.text = _amountText(e.totalAmount);
      if (e.downPayment > 0) _down.text = _amountText(e.downPayment);
      for (final r in e.schedule) {
        _rows.add(_row(r.date, _amountText(r.amount)));
      }
    }
    _openedWith = _snapshot;
  }

  String _amountText(double v) => NumberFormat.decimalPatternDigits(
    locale: Localizations.localeOf(context).toString(),
    decimalDigits: 2,
  ).format(v);

  _HandRate _row(DateTime date, String amount) =>
      _HandRate(date, amount)..focus.addListener(() => setState(() {}));

  /// A row for every rate asked for: the new ones a month after the last.
  void _growRows() {
    if (!_byHand) return;
    while (_rows.length < _rowCount) {
      _rows.add(
        _row(
          _rows.isEmpty ? _start : Installment.addMonths(_rows.last.date, 1),
          '',
        ),
      );
    }
  }

  /// Turning it on the first time starts from the equal split, to correct.
  void _setByHand(bool on) => setState(() {
    _byHand = on;
    _gapRefused = false;
    if (!on) {
      if (_rows.isNotEmpty) _start = _rows.first.date;
      return;
    }
    if (_rowCount == 0) _count.text = '2';
    final total = parseAmount(_total.text);
    final down = parseAmount(_down.text) ?? 0;
    if (_rows.isEmpty && total != null && total > down) {
      final split = splitRates(total - down, _rowCount);
      for (var i = 0; i < split.length; i++) {
        _rows.add(
          _row(Installment.addMonths(_start, i), _amountText(split[i])),
        );
      }
    } else {
      _growRows();
    }
  });

  /// The rates as typed, or none while one of them is not a number yet.
  List<Rate> get _typedRates {
    final rows = _shownRows;
    if (!_byHand || rows.any((r) => totalIssue(r.amount.text) != null)) {
      return const [];
    }
    return [for (final r in rows) Rate(r.date, parseAmount(r.amount.text)!)]
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  @override
  void dispose() {
    for (final c in [_description, _total, _count, _down]) {
      c.dispose();
    }
    for (final f in [_descriptionFocus, _totalFocus, _countFocus, _downFocus]) {
      f.dispose();
    }
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  void _edited() => setState(() {
    _nameError = null;
    _totalError = null;
    _countError = null;
    _downError = null;
    _gapRefused = false;
    for (final r in _rows) {
      r.error = null;
    }
    _growRows();
  });

  void _step(int by) {
    final n = int.tryParse(_count.text.trim()) ?? 0;
    _count.text = '${(n + by).clamp(1, maxRates)}';
    _edited();
  }

  Future<void> _pickDate(DateTime initial, ValueChanged<DateTime> apply) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => apply(DateUtils.dateOnly(picked)));
    }
  }

  /// A list to choose from, with "none" at the top; the answer is the id, or
  /// null for none. Dismissing the sheet changes nothing.
  Future<void> _choose(
    String title,
    Map<String, String> options,
    String? selected,
    void Function(String? id) apply,
  ) async {
    final picked = await showChoiceSheet(
      context,
      title: title,
      noneLabel: context.l10n.commonNone,
      selectedId: selected,
      options: [
        for (final e in options.entries)
          ChoiceOption(id: e.key, title: e.value),
      ],
    );
    if (picked != null && mounted) setState(() => apply(picked.id));
  }

  String _issueText(PlanIssue issue) {
    final l10n = context.l10n;
    return switch (issue) {
      PlanIssue.required => l10n.instRequired,
      PlanIssue.invalid => l10n.instInvalid,
      PlanIssue.notPositive => l10n.instMustBePositive,
      PlanIssue.tooFew => l10n.instAtLeast1,
      PlanIssue.tooMany => l10n.instAtMost(maxRates),
      PlanIssue.downTooHigh => l10n.instDownTooHigh,
    };
  }

  void _say(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(instrumentToast(context, message));
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final name = nameIssue(_description.text);
    final total = totalIssue(_total.text);
    final count = countIssue(_count.text);
    final down = downIssue(_down.text, _total.text);
    final rows = _byHand ? _shownRows : const <_HandRate>[];
    final badRate = rows.any((r) => totalIssue(r.amount.text) != null);
    final gap =
        _byHand &&
        total == null &&
        down == null &&
        scheduleGapCents(
              parseAmount(_total.text)!,
              parseAmount(_down.text) ?? 0,
              [for (final r in rows) parseAmount(r.amount.text)],
            ) !=
            0;
    setState(() {
      _nameError = name == null ? null : _issueText(name);
      _totalError = total == null ? null : _issueText(total);
      _countError = count == null ? null : _issueText(count);
      _downError = down == null ? null : _issueText(down);
      for (final r in rows) {
        final issue = totalIssue(r.amount.text);
        r.error = issue == null ? null : _issueText(issue);
      }
      _gapRefused = gap;
    });
    if (name != null ||
        total != null ||
        count != null ||
        down != null ||
        badRate ||
        gap) {
      return;
    }
    final schedule = _typedRates;
    setState(() => _saving = true);
    final navigator = Navigator.of(context);
    try {
      await ref
          .read(financeServiceProvider)
          .upsertInstallment(
            Installment(
              id: widget.existing?.id ?? '',
              userId: '',
              description: _description.text.trim(),
              totalAmount: parseAmount(_total.text)!,
              installmentCount: int.parse(_count.text.trim()),
              startDate: _start,
              category: _category,
              accountId: _accountId,
              downPayment: parseAmount(_down.text) ?? 0,
              schedule: schedule,
            ),
          );
      navigator.pop();
    } catch (e, st) {
      if (mounted) _say(l10n.instSaveError(errorText(context, e, st)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final currency = ref.watch(currencyProvider);
    final categories = <String>[
      for (final c in ref.watch(categoriesProvider).value ?? const <Category>[])
        if (c.type == 'expense') c.name,
    ];
    final accounts = <String, String>{
      for (final a in ref.watch(accountsProvider).value ?? const <Account>[])
        a.id: a.name,
    };
    final typed = _typedRates;
    final preview = _byHand && typed.isEmpty
        ? null
        : planPreview(
            total: _total.text,
            count: _count.text,
            start: _start,
            down: _down.text,
            schedule: typed,
          );
    final paidDown = parseAmount(_down.text) ?? 0;

    final accountName = accounts[_accountId];

    // the stacked form of a new plan draws the board's calendar and chevrons;
    // the grid of an existing one has none
    Widget trailingIcon(Widget tile, IconData icon) => _editing
        ? tile
        : Stack(
            children: [
              tile,
              Positioned(
                right: 14,
                top: 0,
                bottom: 0,
                child: IgnorePointer(
                  child: Center(child: Icon(icon, size: 20, color: t.soft)),
                ),
              ),
            ],
          );

    final description = DescriptionTile(
      fieldKey: PlanKeys.description,
      controller: _description,
      focus: _descriptionFocus,
      label: l10n.instWhatFor,
      height: _tileHeight,
      onSheet: !_editing,
      autofocus: !_editing,
      error: _nameError,
      onChanged: (_) => _edited(),
    );
    final totalTile = DescriptionTile(
      fieldKey: PlanKeys.total,
      controller: _total,
      focus: _totalFocus,
      label: l10n.instTotal,
      height: _tileHeight,
      onSheet: !_editing,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      error: _totalError,
      onChanged: (_) => _edited(),
      // "2.299,20 €" inline in the grid, the currency at the right of the form
      suffix: _editing ? ' ${currency.currencySymbol}' : null,
      trailing: _editing
          ? null
          : Text(
              currency.currencySymbol,
              style: StrumentoText.value.copyWith(color: t.soft),
            ),
    );
    final countTile = DescriptionTile(
      fieldKey: PlanKeys.count,
      controller: _count,
      focus: _countFocus,
      label: l10n.instRatesLabel,
      height: _tileHeight,
      onSheet: !_editing,
      keyboardType: TextInputType.number,
      error: _countError,
      onChanged: (_) => _edited(),
      // an existing plan says what each rate is where a new one has its display
      suffix: _editing && !_byHand && preview != null
          ? l10n.instRateSuffix(currency.format(preview.rate))
          : null,
      trailing: _editing
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                RoundKey(
                  key: PlanKeys.minus,
                  icon: Icons.remove,
                  label: l10n.instFewer,
                  size: 40,
                  onPressed: () => _step(-1),
                ),
                RoundKey(
                  key: PlanKeys.plus,
                  icon: Icons.add,
                  label: l10n.instMore,
                  size: 40,
                  onPressed: () => _step(1),
                ),
              ],
            ),
    );
    Widget pair(Widget a, Widget b) => Row(
      children: [
        Expanded(child: a),
        const SizedBox(width: 8),
        Expanded(child: b),
      ],
    );

    Widget amountTile({
      required Key key,
      required TextEditingController controller,
      required FocusNode focus,
      required String label,
      String? error,
      String? hint,
    }) => DescriptionTile(
      fieldKey: key,
      hint: hint,
      controller: controller,
      focus: focus,
      label: label,
      height: _tileHeight,
      onSheet: !_editing,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      error: error,
      onChanged: (_) => _edited(),
      // no lone "€" after an empty field
      suffix: _editing && controller.text.isNotEmpty
          ? ' ${currency.currencySymbol}'
          : null,
      trailing: _editing
          ? null
          : Text(
              currency.currencySymbol,
              style: StrumentoText.value.copyWith(color: t.soft),
            ),
    );
    final downTile = amountTile(
      key: PlanKeys.down,
      controller: _down,
      focus: _downFocus,
      label: l10n.instDown,
      hint: _editing ? null : l10n.instOptional,
      error: _downError,
    );
    final byHandTile = DecoratedBox(
      decoration: BoxDecoration(
        color: _editing ? t.tile : t.sheetTile,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: InstrumentRow(
          key: PlanKeys.byHand,
          title: l10n.instByHand,
          subtitle: l10n.instByHandHint,
          toggled: _byHand,
          trailing: InstrumentSwitch(value: _byHand, onChanged: null),
          onTap: () => _setByHand(!_byHand),
          hairline: false,
          vertical: 11,
        ),
      ),
    );

    // the rates one under the other, and what they still miss of the total
    List<Widget> handRates() {
      final rows = _shownRows;
      final total = parseAmount(_total.text);
      final gap = total == null || downIssue(_down.text, _total.text) != null
          ? null
          : scheduleGapCents(total, paidDown, [
              for (final r in rows) parseAmount(r.amount.text),
            ]);
      return [
        for (final (i, r) in rows.indexed) ...[
          const SizedBox(height: 8),
          pair(
            // the amount's line height, or Material's 1.43 sets the two apart
            DefaultTextStyle.merge(
              style: const TextStyle(height: 1.3),
              child: InstrumentTile(
                key: PlanKeys.rateDate(i),
                label: l10n.instRateN(i + 1),
                value: DateFormat('d MMM y', locale).format(r.date),
                height: _tileHeight,
                onSheet: !_editing,
                onPressed: () => _pickDate(r.date, (d) => r.date = d),
              ),
            ),
            amountTile(
              key: PlanKeys.rateAmount(i),
              controller: r.amount,
              focus: r.focus,
              label: l10n.instRateAmount,
              error: r.error,
            ),
          ),
        ],
        if (gap != null) ...[
          const SizedBox(height: 10),
          Padding(
            key: PlanKeys.gap,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              gap > 0
                  ? l10n.instGapLeft(currency.format(gap / 100))
                  : gap < 0
                  ? l10n.instGapOver(currency.format(-gap / 100))
                  : l10n.instGapNone(currency.format(total! - paidDown)),
              style: StrumentoText.detail.copyWith(
                color: _gapRefused ? t.lampText : t.soft,
              ),
            ),
          ),
        ],
      ];
    }

    final dateTile = trailingIcon(
      InstrumentTile(
        key: PlanKeys.date,
        label: l10n.instFirstRateOn,
        value: DateFormat(
          _editing ? 'd MMM y' : 'd MMMM y',
          locale,
        ).format(_start),
        height: _tileHeight,
        onSheet: !_editing,
        onPressed: () => _pickDate(_start, (d) => _start = d),
      ),
      Icons.calendar_today_outlined,
    );
    final categoryTile = trailingIcon(
      InstrumentTile(
        key: PlanKeys.category,
        label: _editing ? l10n.commonCategory : l10n.instCategoryOptional,
        value: _category ?? l10n.commonNone,
        height: _tileHeight,
        onSheet: !_editing,
        onPressed: () => _choose(
          l10n.commonCategory,
          {for (final c in categories) c: c},
          _category,
          (id) => _category = id,
        ),
      ),
      Icons.chevron_right,
    );
    final accountTile = trailingIcon(
      InstrumentTile(
        key: PlanKeys.account,
        label: _editing ? l10n.commonWallet : l10n.instWalletOptional,
        value: accountName ?? l10n.commonNone,
        height: _tileHeight,
        onSheet: !_editing,
        onPressed: () => _choose(
          l10n.commonWallet,
          accounts,
          _accountId,
          (id) => _accountId = id,
        ),
      ),
      Icons.chevron_right,
    );

    final saveButton = BarButton(
      key: PlanKeys.save,
      label: _editing ? l10n.instUpdatePlan : l10n.instAddPlan,
      busy: _saving,
      onPressed: _saving ? null : _save,
    );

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
                child: InstrumentHeader(
                  title: _editing ? l10n.instEditPlan : l10n.instNewPlan,
                  close: true,
                ),
              ),
              if (!_editing)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                  child: InstrumentDisplay(
                    label: _byHand ? l10n.instFirstRate : l10n.instMonthlyRate,
                    figure: preview == null
                        ? null
                        : plainMoney(currency, preview.rate),
                    unit: currency.currencySymbol,
                    figureStyle: StrumentoText.figureHero,
                    caption: preview == null
                        ? (_byHand ? l10n.instByHandHint : l10n.instPerRateHint)
                        : [
                            euphonicA(
                              _byHand
                                  ? l10n.instPreviewByHand(
                                      preview.count,
                                      DateFormat(
                                        'MMMM y',
                                        locale,
                                      ).format(preview.last),
                                    )
                                  : l10n.instPreview(
                                      preview.count,
                                      currency.format(preview.rate),
                                      DateFormat(
                                        'MMMM y',
                                        locale,
                                      ).format(preview.last),
                                    ),
                            ),
                            if (paidDown > 0)
                              l10n.instPlusDown(currency.format(paidDown)),
                          ].join('\n'), // a sentence a line, no orphan words
                  ),
                ),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _editing ? t.body : t.sheet,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                  ),
                  // what scrolls stays inside the sheet's corners
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(
                        14,
                        _editing ? 0 : 14,
                        14,
                        32 + MediaQuery.viewPaddingOf(context).bottom,
                      ),
                      children: _editing
                          ? [
                              pair(description, totalTile),
                              const SizedBox(height: 8),
                              if (_byHand)
                                pair(downTile, countTile)
                              else ...[
                                pair(downTile, dateTile),
                                const SizedBox(height: 8),
                                countTile,
                              ],
                              const SizedBox(height: 8),
                              byHandTile,
                              if (_byHand) ...[
                                ...handRates(),
                                const SizedBox(height: 8),
                              ] else
                                const SizedBox(height: 8),
                              pair(categoryTile, accountTile),
                              const SizedBox(height: 14),
                              _LinkedPayments(
                                plan: widget.existing!,
                                now: _today,
                                saveButton: saveButton,
                              ),
                            ]
                          : [
                              description,
                              const SizedBox(height: 8),
                              pair(totalTile, downTile),
                              const SizedBox(height: 8),
                              countTile,
                              if (!_byHand) ...[
                                const SizedBox(height: 8),
                                dateTile,
                              ],
                              const SizedBox(height: 8),
                              byHandTile,
                              if (_byHand) ...handRates(),
                              const SizedBox(height: 8),
                              categoryTile,
                              const SizedBox(height: 8),
                              accountTile,
                              const SizedBox(height: 16),
                              saveButton,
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

/// The real charges tied to a plan, and a way to tie one more.
///
/// The plan's own schedule ("7 rates due by now") says what *should* have been
/// charged; these links say what actually was, so a rate nobody recorded is
/// visible instead of implied.
///
/// ponytail: the list to attach from is every expense tied to no plan, newest
/// first, 60 at most: no amount or date matching. A "likely rates first" order
/// is the upgrade if the list gets long to scroll.
class _LinkedPayments extends ConsumerWidget {
  const _LinkedPayments({
    required this.plan,
    required this.now,
    required this.saveButton,
  });

  final Installment plan;
  final DateTime now;
  final Widget saveButton;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final currency = ref.watch(currencyProvider);
    final txns = ref.watch(installmentTransactionsProvider).value ?? const [];
    final accounts = <String, String>{
      for (final a in ref.watch(accountsProvider).value ?? const <Account>[])
        a.id: a.name,
    };
    final linked = txns.where((x) => x.installmentId == plan.id).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    // the down payment is a movement to find too
    final due = plan.duePayments(now);
    final missing = due - linked.length;
    final finance = ref.read(financeServiceProvider);

    String owedAs(Transaction x) => '−${plainMoney(currency, x.amount.abs())}';
    void unlink(Transaction x) =>
        finance.linkTransactionToInstallment(x.id, null);
    String when(Transaction x) =>
        '${DateFormat('d MMMM', locale).format(x.date)}, ${accounts[x.accountId] ?? '—'}';

    Future<void> attach() async {
      final candidates = [
        for (final x in txns)
          if (x.isExpense && x.installmentId == null) x,
      ]..sort((a, b) => b.date.compareTo(a.date));
      final picked = await showChoiceSheet(
        context,
        title: l10n.instAttachPayment,
        emptyLabel: l10n.instNoCandidates,
        options: [
          for (final x in candidates.take(60))
            ChoiceOption(
              id: x.id,
              title: reimburseTitle(x),
              subtitle: when(x),
              amount: owedAs(x),
            ),
        ],
      );
      final id = picked?.id;
      if (id != null) await finance.linkTransactionToInstallment(id, plan.id);
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.sheet,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.instLinkedPayments,
                    style: StrumentoText.value.copyWith(
                      fontWeight: FontWeight.w600,
                      color: t.ink,
                    ),
                  ),
                ),
                Text(
                  l10n.instLinkedOf(linked.length, due),
                  style: StrumentoText.label.copyWith(color: t.soft),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (missing > 0) ...[
                  const _DashedMark(key: PlanKeys.missingMark),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    missing <= 0
                        ? l10n.instAllAccounted
                        : plan.downPayment > 0
                        ? l10n.instMissingPayments(missing)
                        : l10n.instMissing(missing),
                    style: StrumentoText.detail.copyWith(color: t.ink),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            for (final x in linked)
              Padding(
                key: PlanKeys.linked(x.id),
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            reimburseTitle(x),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: StrumentoText.detail.copyWith(color: t.ink),
                          ),
                          Text(
                            when(x),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: StrumentoText.label.copyWith(color: t.soft),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      owedAs(x),
                      style: StrumentoText.detail.copyWith(color: t.ink),
                    ),
                    Semantics(
                      button: true,
                      label: l10n.instUnlink,
                      onTap: () => unlink(x),
                      excludeSemantics: true,
                      child: Pressable(
                        key: PlanKeys.unlink(x.id),
                        onPressed: () => unlink(x),
                        pressedScale: 0.9,
                        builder: (context, pressed) => SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(Icons.link_off, size: 18, color: t.soft),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 5,
                  child: BarButton(
                    key: PlanKeys.attach,
                    label: l10n.txAttach,
                    tone: BarButtonTone.secondary,
                    onSheet: true,
                    onPressed: attach,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(flex: 8, child: saveButton),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The neutral mark of a rate due with no movement: a dashed circle, never a
/// lamp (a thing to link, not a decision).
class _DashedMark extends StatelessWidget {
  const _DashedMark({super.key});

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return CustomPaint(
      size: const Size.square(14),
      painter: _DashedCirclePainter(t.soft),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  _DashedCirclePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final rect = Offset.zero & size;
    const dashes = 10;
    const sweep = math.pi * 2 / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(rect.deflate(1), i * sweep, sweep * 0.55, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter old) => old.color != color;
}
