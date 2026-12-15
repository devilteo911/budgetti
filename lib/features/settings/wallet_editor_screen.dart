import 'dart:convert';

import 'package:budgetti/core/add_rules.dart'
    show amountEntryText, amountOf, pressAmountKey;
import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/piva_form_rules.dart' show entryFigure;
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/discard_guard.dart';
import 'package:budgetti/core/widgets/instrument/confirm_sheet.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/keypad.dart';
import 'package:budgetti/core/widgets/instrument/switch.dart';
import 'package:budgetti/core/widgets/instrument/tile.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/features/transactions/widgets/add_parts.dart'
    show DescriptionTile;
import 'package:budgetti/models/account.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

/// What a test finds in the account editor by.
class WalletEditorKeys {
  WalletEditorKeys._();

  static const name = Key('wallet-name');
  static const date = Key('wallet-date');
  static const isDefault = Key('wallet-default');
}

/// *Modifica conto* / *Nuovo conto*: a full screen over everything, the cross
/// to leave it. The initial amount is the display, typed on the keypad of
/// Aggiungi; the name and the day it counts from are tiles, the default a
/// switch; *Elimina* takes the keypad's extra slot, only for an account that
/// exists (and asks first). Leaving with something changed asks too.
class WalletEditorScreen extends ConsumerStatefulWidget {
  const WalletEditorScreen({super.key, this.wallet, this.now});

  final Account? wallet;

  /// Today, for the tests; the clock otherwise.
  final DateTime? now;

  @override
  ConsumerState<WalletEditorScreen> createState() => _WalletEditorScreenState();
}

class _WalletEditorScreenState extends ConsumerState<WalletEditorScreen> {
  static const _gap = 8.0;
  static const _tileHeight = 72.0;

  // the board's value: the module's 16, semibold
  static final _valueStyle = StrumentoText.value.copyWith(
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  final _name = TextEditingController();
  final _nameFocus = FocusNode();

  /// The amount as the keypad holds it, without a sign ("1240.50").
  late String _amount;

  /// The keypad cannot type a minus: an account that opened below zero keeps it.
  late final bool _negative;
  DateTime? _date;
  late bool _default;
  bool _saving = false;
  bool _nameMissing = false;

  String get _snapshot =>
      jsonEncode([_name.text, _amount, _date?.toIso8601String(), _default]);
  late final String _openedWith;

  @override
  void initState() {
    super.initState();
    final w = widget.wallet;
    _name.text = w?.name ?? '';
    // two decimals, never three: parseAmount reads "1.005" as thousands
    _amount = w == null ? '' : amountEntryText(w.initialBalance.abs());
    _negative = (w?.initialBalance ?? 0) < 0;
    _date = w == null
        ? DateUtils.dateOnly(widget.now ?? DateTime.now())
        : w.initialBalanceDate;
    _default = w?.isDefault ?? false;
    _openedWith = _snapshot;
    _nameFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _say(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(instrumentToast(context, message));
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? widget.now ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _date = DateUtils.dateOnly(picked));
    }
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameMissing = true);
      return;
    }
    final typed = amountOf(_amount);
    // a cleared amount is 0, not -0.0
    final amount = _negative && typed != 0 ? -typed : typed;
    final w = widget.wallet;
    final service = ref.read(financeServiceProvider);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      if (w != null) {
        await service.updateAccount(
          w.copyWith(
            name: name,
            initialBalance: amount,
            isDefault: _default,
            initialBalanceDate: _date,
          ),
        );
      } else {
        final profile = ref.read(userProfileProvider).value;
        await service.addAccount(
          Account(
            id: const Uuid().v4(),
            name: name,
            initialBalance: amount,
            balance: amount,
            isDefault: _default,
            initialBalanceDate: _date,
            currency: profile?['currency'] ?? 'EUR',
            providerName: 'Local',
          ),
        );
      }
      navigator.pop();
    } catch (e, st) {
      if (mounted) {
        _say(context.l10n.txError(errorText(context, e, st)));
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _delete() async {
    final w = widget.wallet!;
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final yes = await showConfirmSheet(
      context,
      title: l10n.setDeleteWalletTitle,
      body: l10n.setDeleteWalletBody(w.name),
      cancelLabel: l10n.commonCancel,
      confirmLabel: l10n.commonDelete,
    );
    if (!yes || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(financeServiceProvider).deleteAccount(w.id);
      navigator.pop();
    } catch (e, st) {
      if (mounted) {
        _say(l10n.txError(errorText(context, e, st)));
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final symbols = NumberFormat.decimalPattern(locale).symbols;
    final currency = ref.watch(currencyProvider);
    final typing =
        _nameFocus.hasFocus && MediaQuery.viewInsetsOf(context).bottom > 0;

    final typed = entryFigure(
      _amount,
      group: symbols.GROUP_SEP,
      decimal: symbols.DECIMAL_SEP,
    );
    final figure = typed != null && _negative ? '−$typed' : typed;

    final dateTile = InstrumentTile(
      key: WalletEditorKeys.date,
      label: l10n.setStartingDate,
      value: _date == null
          ? l10n.setAllTransactions
          : DateFormat.yMMMd(locale).format(_date!),
      height: _tileHeight,
      valueStyle: _valueStyle,
      onPressed: _pickDate,
    );

    return DiscardGuard(
      isDirty: () => _snapshot != _openedWith,
      child: Scaffold(
        backgroundColor: t.body,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      InstrumentHeader(
                        title: widget.wallet == null
                            ? l10n.setNewWallet
                            : l10n.setEditWallet,
                        close: true,
                      ),
                      InstrumentDisplay(
                        label: l10n.setInitialAmount,
                        figure: figure,
                        unit: currency.currencySymbol,
                        figureStyle: StrumentoText.figureBoard,
                        editing: true,
                      ),
                      const SizedBox(height: _gap),
                      Row(
                        children: [
                          Expanded(
                            child: DescriptionTile(
                              fieldKey: WalletEditorKeys.name,
                              controller: _name,
                              focus: _nameFocus,
                              label: l10n.setFieldName,
                              error: _nameMissing ? l10n.setErrName : null,
                              height: _tileHeight,
                              onChanged: (_) =>
                                  setState(() => _nameMissing = false),
                            ),
                          ),
                          const SizedBox(width: _gap),
                          Expanded(child: dateTile),
                        ],
                      ),
                      const SizedBox(height: _gap),
                      // the board centres the switch on the tile, not on its label row
                      Stack(
                        alignment: Alignment.centerRight,
                        children: [
                          InstrumentTile(
                            key: WalletEditorKeys.isDefault,
                            label: l10n.setWalletDefault,
                            value: _default ? l10n.commonYes : l10n.commonNo,
                            height: _tileHeight,
                            valueStyle: _valueStyle,
                            onPressed: () =>
                                setState(() => _default = !_default),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 14),
                            child: IgnorePointer(
                              child: ExcludeSemantics(
                                child: InstrumentSwitch(
                                  value: _default,
                                  onChanged: null,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              // at the foot, as the board has it; the system keyboard (the name
              // tile) takes its place while it is up
              if (!typing)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
                  child: Keypad(
                    decimal: symbols.DECIMAL_SEP,
                    onKey: (k) =>
                        setState(() => _amount = pressAmountKey(_amount, k)),
                    // an account that exists can be deleted, a new one has nothing yet
                    showScan: widget.wallet != null,
                    onScan: _saving ? null : _delete,
                    scanText: l10n.commonDelete,
                    scanLabel: l10n.commonDelete,
                    onSave: _saving ? null : _save,
                    saveLabel: l10n.commonSave,
                    backLabel: l10n.addBackspace,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
