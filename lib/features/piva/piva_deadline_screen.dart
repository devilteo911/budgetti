import 'dart:convert';

import 'package:budgetti/core/add_rules.dart'
    show amountEntryText, amountOf, pressAmountKey, tileDate;
import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/piva_form_rules.dart';
import 'package:budgetti/core/piva_rules.dart'
    show coveredByLinks, itemsOf, savedRow;
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/discard_guard.dart';
import 'package:budgetti/core/widgets/instrument/choice_sheet.dart';
import 'package:budgetti/core/widgets/instrument/confirm_sheet.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/keypad.dart';
import 'package:budgetti/core/widgets/instrument/switch.dart';
import 'package:budgetti/core/widgets/instrument/tile.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/features/piva/piva_entry_sheet.dart';
import 'package:budgetti/features/piva/piva_format.dart';
import 'package:budgetti/features/piva/piva_payments_screen.dart';
import 'package:budgetti/features/transactions/widgets/add_parts.dart'
    show DescriptionTile;
import 'package:budgetti/models/piva.dart'
    show PivaCommitment, PivaDeadline, PivaPaymentData, isPassThrough, itemName;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// What a test finds on the screen by.
class PivaDeadlineKeys {
  PivaDeadlineKeys._();

  static const label = Key('piva-dl-label');
  static const kind = Key('piva-dl-kind');
  static const due = Key('piva-dl-due');
  static const paid = Key('piva-dl-paid');
  static const note = Key('piva-dl-note');
  static const item = Key('piva-dl-item');
  static const payments = Key('piva-dl-payments');
}

/// *Modifica scadenza* / *Nuova scadenza* (`PartitaIVA.png`, *Una scadenza*): the
/// amount of a deadline typed on the keypad of Aggiungi, under the display that
/// names it; four tiles for what the accountant says besides (the kind, the day,
/// whether it is paid, a note) and, in the keypad's extra slot, *Elimina* — or
/// *Torna alla stima* when the saved row replaced an estimate. Mirrors the edit
/// form of the web's `PivaForecast.tsx`.
///
/// [deadline] null is a new, hand-made deadline. One with a non-empty `key` is a
/// calendar deadline: its label and kind are fixed text, only what the
/// accountant says (amount, day, note, payment) is edited. [markPaid] opens it
/// with "Pagata" already on. [canRevert] says that once the saved row is gone an
/// estimate with the same `key` remains, so the destructive key reads "Torna
/// alla stima" and not "Elimina". [now] is for tests.
///
/// A commitment made of several items (soggettivo and integrativo) is edited an
/// item at a time: the *Voce* tile picks the one the keypad types, everything
/// else is the commitment's. *Pagamenti* opens the expenses that pay it.
///
/// The whole form is read from the widget once, in `initState`: a sync that
/// changes the row underneath must not touch what is being typed, and saving
/// wins because its `lastUpdated` is the newest. The day is picked on the
/// system's date picker, as the first rate of a plan is: a deadline sits months
/// away, which the jog wheel of Aggiungi (a day per turn, never past today)
/// cannot reach.
class PivaDeadlineScreen extends ConsumerStatefulWidget {
  const PivaDeadlineScreen({
    super.key,
    this.deadline,
    this.markPaid = false,
    this.canRevert = false,
    this.now,
  });

  final PivaDeadline? deadline;
  final bool markPaid, canRevert;
  final DateTime? now;

  @override
  ConsumerState<PivaDeadlineScreen> createState() => _PivaDeadlineScreenState();
}

class _PivaDeadlineScreenState extends ConsumerState<PivaDeadlineScreen> {
  static const _gap = 8.0;

  /// The deadline the screen opened on: everything below reads this, never
  /// `widget.deadline` again.
  late final PivaDeadline? _deadline;
  late final DateTime _now;
  late final TextEditingController _label;
  final _labelFocus = FocusNode();

  /// The rows of the calendar behind [_deadline]; empty for a new one.
  late final List<PivaDeadline> _items;

  /// Their amounts as the keypad holds them, always with a dot, and the one it is
  /// typing. A saved estimate is prefilled too: saving it freezes it as the
  /// official amount.
  late final List<String> _amounts;
  int _at = 0;

  /// What [_amounts] read when the screen opened: the keypad shows two decimals,
  /// so an amount left alone is written as it was.
  late final List<String> _opened;

  String get _amount => _amounts[_at];

  /// Whether the linked expenses alone settle it: "Pagata" is then theirs to say.
  bool get _byLinks => _items.isNotEmpty && _items.every(coveredByLinks);
  late String _kind;
  DateTime? _due;
  late String _note;
  late bool _paid;
  late DateTime _paidDate;

  bool _saving = false;

  /// The first rule the last Save broke: said on the display or the tile it is
  /// about, gone with the next edit.
  DeadlineIssue? _issue;

  /// A hand-made (or new) deadline names itself and picks its kind; a calendar
  /// one has both fixed.
  bool get _handMade => _items.isEmpty || _items.first.key.isEmpty;

  /// Everything the form holds, compared against the snapshot taken when the
  /// screen opened.
  String get _snapshot => jsonEncode([
    _kind,
    _label.text,
    _amounts,
    _due?.toIso8601String(),
    _note,
    _paid,
    _paid ? _paidDate.toIso8601String() : null,
  ]);
  late final String _openedWith;

  @override
  void initState() {
    super.initState();
    final d = _deadline = widget.deadline;
    _now = widget.now ?? DateTime.now();
    _label = TextEditingController(text: d?.label ?? '');
    _items = d == null ? const [] : itemsOf(d);
    _opened = d == null
        ? const ['']
        : [for (final r in _items) amountEntryText(r.amount)];
    _amounts = [..._opened];
    // The server keeps `kind` as text: anything but `contributi` is `imposta`.
    _kind = storedKind(d?.kind ?? '');
    _due = d?.dueDate == null ? null : DateUtils.dateOnly(d!.dueDate!);
    _note = d?.note ?? '';
    _paid = widget.markPaid || d?.paidDate != null;
    _paidDate = DateUtils.dateOnly(d?.paidDate ?? _now);
    _openedWith = _snapshot;
    _labelFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _label.dispose();
    _labelFocus.dispose();
    super.dispose();
  }

  /// Every edit goes through here: the screen rebuilds (so `DiscardGuard` sees
  /// the new snapshot) and a refusal left over from the last save is gone.
  void _changed(VoidCallback edit) => setState(() {
    edit();
    _issue = null;
  });

  void _say(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(instrumentToast(context, message));
  }

  Future<DateTime?> _pick(DateTime? current) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? _now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    return picked == null ? null : DateUtils.dateOnly(picked);
  }

  Future<void> _pickDue() async {
    final picked = await _pick(_due);
    if (picked != null && mounted) _changed(() => _due = picked);
  }

  Future<void> _pickKind() async {
    final l10n = context.l10n;
    final picked = await showChoiceSheet(
      context,
      title: l10n.pivaDlKind,
      selectedId: _kind,
      options: const [
        ChoiceOption(id: 'imposta', title: pivaTaxKind),
        ChoiceOption(id: 'contributi', title: pivaContributions),
      ],
    );
    final id = picked?.id;
    if (id != null && mounted) _changed(() => _kind = id);
  }

  /// "Pagata": off, a touch turns it on (today); on, a touch offers to move the
  /// day or to take it back.
  Future<void> _togglePaid() async {
    if (_byLinks) return;
    if (!_paid) {
      _changed(() => _paid = true);
      return;
    }
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final picked = await showChoiceSheet(
      context,
      title: l10n.pivaDlPaidOnLabel,
      noneLabel: l10n.pivaDlUnpaid,
      // names no option: with null "Non pagata" would read as the chosen one
      selectedId: 'paid',
      options: [
        ChoiceOption(
          id: 'day',
          title: l10n.pivaDlChangeDay,
          subtitle: pivaDay(_paidDate, locale, year: true),
        ),
      ],
    );
    if (picked == null || !mounted) return;
    if (picked.id == null) {
      _changed(() => _paid = false);
      return;
    }
    final day = await _pick(_paidDate);
    if (day != null && mounted) _changed(() => _paidDate = day);
  }

  Future<void> _pickItem() async {
    final currency = ref.read(currencyProvider);
    final picked = await showChoiceSheet(
      context,
      title: context.l10n.pivaDlItem,
      selectedId: '$_at',
      options: [
        for (final (i, r) in _items.indexed)
          ChoiceOption(
            id: '$i',
            title: itemName(r),
            subtitle: isPassThrough(r)
                ? context.l10n.pivaDlTypePassThrough
                : null,
            amount: currency.format(amountOf(_amounts[i])),
          ),
      ],
    );
    final id = picked?.id;
    if (id != null && mounted) setState(() => _at = int.parse(id));
  }

  Future<void> _openPayments(PivaCommitment c) async {
    final navigator = Navigator.of(context);
    final closed = await navigator.push<bool>(
      MaterialPageRoute(builder: (_) => PivaPaymentsScreen(commitment: c)),
    );
    // closed at what was paid: the amounts typed here are not the ones any more
    if ((closed ?? false) && mounted) navigator.pop();
  }

  Future<void> _editNote() async {
    final typed = await showPivaEntry(
      context,
      title: context.l10n.pivaDlNote,
      initial: _note,
      capitalization: TextCapitalization.sentences,
    );
    if (typed != null && mounted) _changed(() => _note = typed.trim());
  }

  void _key(String key) =>
      _changed(() => _amounts[_at] = pressAmountKey(_amount, key));

  Future<void> _save() async {
    for (final (i, amount) in _amounts.indexed) {
      final issue = deadlineIssue(
        amount: amount,
        due: _due,
        labelRequired: _handMade,
        label: _label.text,
      );
      if (issue != null) {
        setState(() {
          _issue = issue;
          if (issue == DeadlineIssue.amount) _at = i;
        });
        return;
      }
    }
    final d = _deadline;
    final navigator = Navigator.of(context);
    setState(() {
      _issue = null;
      _saving = true;
    });
    try {
      final finance = ref.read(financeServiceProvider);
      if (d == null || _items.length == 1) {
        final r = _items.firstOrNull;
        await finance.savePivaPayment(
          id: d?.paymentId,
          key: r?.key ?? '',
          kind: _kind,
          label: _label.text,
          dueDate: _due,
          amount: r != null && _amount == _opened.first
              ? r.amount
              : amountOf(_amount),
          paidDate: _paid && !_byLinks ? _paidDate : null,
          note: _note,
        );
      } else {
        await finance.savePivaPayments(_itemRows(d));
      }
      // `_saving` stays set: the key must not take a second tap while the
      // screen slides away.
      navigator.pop();
    } catch (e, st) {
      if (mounted) {
        _say(context.l10n.pivaDlSaveError(errorText(context, e, st)));
        setState(() => _saving = false);
      }
    }
  }

  /// The items to write: those something changed on, or all of them when nothing
  /// did (saving an estimate as it is freezes it, as for a deadline of one item).
  List<PivaPaymentData> _itemRows(PivaDeadline d) {
    final sameDue = d.dueDate != null && DateUtils.isSameDay(d.dueDate, _due);
    final rows = <(PivaDeadline, PivaPaymentData)>[
      for (final (i, r) in _items.indexed)
        (
          r,
          savedRow(
            r,
            amount: _amounts[i] == _opened[i] ? null : amountOf(_amounts[i]),
            // an item with a day of its own keeps it unless the day was picked
            dueDate: sameDue && r.dueDate != null ? null : _due,
            paidDate: !_paid || coveredByLinks(r)
                ? null
                : d.paidDate != null &&
                      DateUtils.isSameDay(_paidDate, d.paidDate)
                ? r.paidDate ?? _paidDate
                : _paidDate,
            // the note is one for the commitment: it stands on the first item
            note: _note == d.note
                ? null
                : i == 0
                ? _note
                : '',
          ),
        ),
    ];
    final changed = [
      for (final (r, p) in rows)
        if (p.amount != r.amount ||
            p.dueDate != r.dueDate ||
            p.paidDate != (coveredByLinks(r) ? null : r.paidDate) ||
            p.note != r.note)
          p,
    ];
    return changed.isEmpty ? [for (final (_, p) in rows) p] : changed;
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final d = _deadline;
    if (d == null || d.paymentId == null) return;
    final revert = widget.canRevert;
    final navigator = Navigator.of(context);
    final ok = await showConfirmSheet(
      context,
      title: revert ? l10n.pivaDlRevertTitle : l10n.pivaDlDeleteTitle,
      body: revert
          ? l10n.pivaDlRevertBody(d.label)
          : l10n.pivaDlDeleteBody(d.label),
      cancelLabel: l10n.commonCancel,
      confirmLabel: revert ? l10n.pivaDlBackToEstimate : l10n.commonDelete,
    );
    if (!ok || !mounted) return;
    setState(() => _saving = true);
    try {
      final finance = ref.read(financeServiceProvider);
      for (final r in _items) {
        if (r.paymentId case final id?) await finance.deletePivaPayment(id);
      }
      // One added by hand is gone: its payments are free again.
      if (_handMade && d is PivaCommitment) {
        for (final t in d.payments) {
          await finance.linkTransactionToCommitment(t.id, null);
        }
      }
      navigator.pop();
    } catch (e, st) {
      if (mounted) {
        _say(l10n.pivaDlDeleteError(errorText(context, e, st)));
        setState(() => _saving = false);
      }
    }
  }

  /// The kind of a calendar deadline, as the tile's fixed value.
  String get _kindName =>
      _kind == 'contributi' ? pivaContributions : pivaTaxKind;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final currency = ref.watch(currencyProvider);
    final symbols = NumberFormat.decimalPattern(locale).symbols;
    final d = _deadline;
    final item = _items.isEmpty ? null : _items[_at];
    final several = _items.length > 1;
    final origin = deadlineOrigin(item);
    // links made from here change what is paid while the form stays as typed
    final live = d is! PivaCommitment
        ? null
        : ref
                  .watch(pivaDeadlinesProvider)
                  .where((c) => c.key == d.key)
                  .firstOrNull ??
              d;
    // the payments tile takes a row: the others give it up, so Save stays in view
    final tileHeight = live == null ? 104.0 : 80.0;
    final typing =
        _labelFocus.hasFocus && MediaQuery.viewInsetsOf(context).bottom > 0;

    final name = _handMade
        ? (_label.text.trim().isEmpty ? null : _label.text.trim())
        : pivaNoBreak(several ? itemName(item!) : d!.label);
    final refusal = switch (_issue) {
      DeadlineIssue.amount => l10n.pivaDlErrAmount,
      DeadlineIssue.due => l10n.pivaDlErrDue,
      _ => null,
    };
    final caption =
        refusal ??
        (several
            ? l10n.pivaDlItemOf(
                d!.label,
                currency.format(
                  _amounts.fold<double>(0, (a, x) => a + amountOf(x)),
                ),
              )
            : item != null && isPassThrough(item)
            ? l10n.pivaDlTypePassThrough
            : null);

    final itemTile = InstrumentTile(
      key: PivaDeadlineKeys.item,
      label: l10n.pivaDlItem,
      value: item == null ? '' : itemName(item),
      height: tileHeight,
      adornment: Icon(Icons.unfold_more, size: 20, color: t.ink),
      onPressed: _pickItem,
    );
    final kindTile = InstrumentTile(
      key: PivaDeadlineKeys.kind,
      label: l10n.pivaDlKind,
      value: _kindName,
      height: tileHeight,
      // the kind of a calendar deadline is fixed: the tile only says it
      inert: !_handMade,
      onPressed: _handMade ? _pickKind : null,
      adornment: _handMade
          ? Icon(Icons.unfold_more, size: 20, color: t.ink)
          : null,
    );
    final dueTile = InstrumentTile(
      key: PivaDeadlineKeys.due,
      label: live != null && live.paid > 0 && live.remaining > 0
          ? l10n.pivaDlNextPayment
          : l10n.pivaDlDueOn,
      value: _due == null
          ? l10n.pivaDlPickDate
          : tileDate(
              _due!,
              _now,
              today: l10n.movToday,
              yesterday: l10n.movYesterday,
              locale: locale,
            ),
      placeholder: _due == null,
      flagged: _issue == DeadlineIssue.due,
      height: tileHeight,
      adornment: Icon(Icons.calendar_today_outlined, size: 20, color: t.ink),
      onPressed: _pickDue,
    );
    final paidTile = InstrumentTile(
      key: PivaDeadlineKeys.paid,
      label: l10n.pivaDlPaid,
      value: _paid
          ? tileDate(
              _paidDate,
              _now,
              today: l10n.movToday,
              yesterday: l10n.movYesterday,
              locale: locale,
            )
          : l10n.pivaDlPaidNo,
      height: tileHeight,
      inert: _byLinks,
      adornment: _byLinks
          ? null
          : InstrumentSwitch(value: _paid, onChanged: null),
      onPressed: _byLinks ? null : _togglePaid,
    );
    final noteTile = InstrumentTile(
      key: PivaDeadlineKeys.note,
      label: l10n.pivaDlNote,
      value: _note.isEmpty ? l10n.commonAdd : _note,
      height: tileHeight,
      adornment: Icon(Icons.edit_outlined, size: 20, color: t.ink),
      onPressed: _editNote,
    );

    Widget pair(Widget a, Widget b) => Row(
      children: [
        Expanded(child: a),
        const SizedBox(width: _gap),
        Expanded(child: b),
      ],
    );

    return DiscardGuard(
      isDirty: () => _snapshot != _openedWith,
      child: Scaffold(
        backgroundColor: t.body,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InstrumentHeader(
                  title: d == null ? l10n.pivaDlNew : l10n.pivaDlEdit,
                  close: true,
                ),
                InstrumentDisplay(
                  label: switch (origin) {
                    DeadlineOrigin.official => l10n.pivaDlOriginOfficial,
                    DeadlineOrigin.estimate => l10n.pivaDlOriginEstimate,
                    // what a new deadline becomes: the accountant's figure
                    DeadlineOrigin.fresh => l10n.pivaDlOriginOfficial,
                  },
                  lamp: deadlineFormLit(
                    row: item,
                    amount: _amount,
                    due: _due,
                    paid: _paid,
                    today: _now,
                  ),
                  figure: entryFigure(
                    _amount,
                    group: symbols.GROUP_SEP,
                    decimal: symbols.DECIMAL_SEP,
                  ),
                  unit: currency.currencySymbol,
                  figureStyle: StrumentoText.figureBoard,
                  figureGap: 30,
                  titleGap: 4,
                  editing: true,
                  title: name,
                  caption: caption,
                  captionAlert: refusal != null,
                ),
                const SizedBox(height: _gap),
                if (_handMade) ...[
                  DescriptionTile(
                    key: PivaDeadlineKeys.label,
                    controller: _label,
                    focus: _labelFocus,
                    label: l10n.pivaDlLabel,
                    hint: l10n.pivaDlLabelHint,
                    error: _issue == DeadlineIssue.label
                        ? l10n.pivaDlErrLabel
                        : null,
                    height: 66,
                    onChanged: (_) => _changed(() {}),
                  ),
                  const SizedBox(height: _gap),
                ],
                pair(several ? itemTile : kindTile, dueTile),
                const SizedBox(height: _gap),
                pair(paidTile, noteTile),
                if (live != null) ...[
                  const SizedBox(height: _gap),
                  InstrumentTile(
                    key: PivaDeadlineKeys.payments,
                    label: l10n.pivaDlPayments,
                    value: live.payments.isEmpty
                        ? l10n.txAttach
                        : l10n.pivaDlPaidOf(
                            currency.format(live.paid),
                            currency.format(live.amount),
                          ),
                    placeholder: live.payments.isEmpty,
                    trailing: Icon(Icons.chevron_right, color: t.ink),
                    onPressed: () => _openPayments(live),
                  ),
                ],
                SizedBox(height: live == null ? 27 : 14),
                if (!typing)
                  Keypad(
                    decimal: symbols.DECIMAL_SEP,
                    onKey: _key,
                    // Only a saved row can be taken back or deleted: an estimate
                    // and a new deadline have nothing behind them.
                    showScan: d?.paymentId != null,
                    onScan: _saving ? null : _delete,
                    scanText: widget.canRevert
                        ? l10n.pivaDlBackToEstimate
                        : l10n.commonDelete,
                    scanLabel: widget.canRevert
                        ? l10n.pivaDlBackToEstimate
                        : l10n.commonDelete,
                    onSave: _saving ? null : _save,
                    saveLabel: l10n.commonSave,
                    backLabel: l10n.addBackspace,
                  ),
                SizedBox(height: live == null ? 24 : 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
