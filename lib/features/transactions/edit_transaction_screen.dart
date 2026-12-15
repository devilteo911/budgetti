import 'package:budgetti/core/add_rules.dart';
import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/discard_guard.dart';
import 'package:budgetti/core/widgets/instrument/keypad.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/core/widgets/instrument/segments.dart';
import 'package:budgetti/features/transactions/widgets/add_parts.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// "Modifica": the amount, the note and the kind of a transaction, on the keypad
/// of Aggiungi. Everything else is set from the page. Saves itself and pops the
/// row it wrote (null when closed); a refusal is said on the display.
///
/// A giroconto keeps its kind (it needs the two accounts the page has tiles for)
/// and no other kind becomes one: the switch offers Spesa and Entrata. A shared
/// expense and a reimbursement keep theirs too, or the split or the link would be
/// lost without a word: they have no switch.
class EditTransactionScreen extends ConsumerStatefulWidget {
  const EditTransactionScreen({super.key, required this.transaction});

  static const displayKey = Key('edit-display');
  static const noteKey = Key('edit-note');

  final Transaction transaction;

  @override
  ConsumerState<EditTransactionScreen> createState() =>
      _EditTransactionScreenState();
}

class _EditTransactionScreenState extends ConsumerState<EditTransactionScreen> {
  late final String _openedWith = amountEntryText(_tx.amount.abs());
  late String _amount = _openedWith;
  late String _type = _tx.type == 'transfer'
      ? 'transfer'
      : _tx.isIncome
      ? 'income'
      : 'expense';
  late final _note = TextEditingController(text: _tx.description);
  final _noteFocus = FocusNode();

  String? _message;
  bool _noteRefused = false;
  bool _saving = false;

  Transaction get _tx => widget.transaction;

  bool get _fixedKind =>
      _tx.type == 'transfer' ||
      _tx.othersShare > 0 ||
      (_tx.reimbursesId ?? '').isNotEmpty;

  @override
  void initState() {
    super.initState();
    _noteFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _note.dispose();
    _noteFocus.dispose();
    super.dispose();
  }

  bool get _dirty =>
      _amount != _openedWith ||
      _note.text != _tx.description ||
      _type != (_tx.isIncome ? 'income' : _tx.type);

  void _key(String key) => setState(() {
    _amount = pressAmountKey(_amount, key);
    _message = null;
  });

  void _setType(String type) => setState(() {
    _type = type;
    _message = null;
  });

  Future<void> _save() async {
    if (_saving) return;
    final l10n = context.l10n;
    final amount = amountOf(_amount);
    final note = _note.text.trim();
    String? message;
    if (amount <= 0) {
      message = l10n.txEnterAmount;
    } else if (_type == 'expense' && _tx.othersShare > amount) {
      // The service would clamp a share above the amount down without a word;
      // the editor and the web refuse it, so this does too.
      message = l10n.txShareTooMuch;
    }
    setState(() {
      _noteRefused = note.isEmpty;
      _message = message;
    });
    if (message != null || note.isEmpty) return;

    final categories = ref.read(categoriesProvider).value ?? const [];
    final kindChanged =
        _type != 'transfer' && (_type == 'income') != _tx.isIncome;
    final updated = _tx.copyWith(
      description: note,
      amount: _type == 'expense' ? -amount : amount,
      type: _type,
      // A rata is an expense's: it does not follow the row into an income.
      clearInstallment: kindChanged && _type == 'income',
      // The old category belongs to the other kind: the first of the new one
      // stands in, and the page's Categoria tile is a touch away.
      category: kindChanged
          ? categories.where((c) => c.type == _type).firstOrNull?.name ??
                _tx.category
          : _tx.category,
    );
    final finance = ref.read(financeServiceProvider);
    setState(() => _saving = true);
    try {
      await finance.updateTransaction(updated);
    } catch (e, st) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _message = l10n.txError(errorText(context, e, st));
      });
      return;
    }
    if (mounted) Navigator.of(context).pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final currency = ref.watch(currencyProvider);
    ref.watch(categoriesProvider); // kept alive: a change of kind reads it
    final decimal = NumberFormat.decimalPattern(locale).symbols.DECIMAL_SEP;
    final shown = _amount.isEmpty ? null : _amount.replaceAll('.', decimal);
    final typing =
        _noteFocus.hasFocus && MediaQuery.viewInsetsOf(context).bottom > 0;

    return DiscardGuard(
      isDirty: () => _dirty,
      child: Scaffold(
        backgroundColor: t.body,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 56,
                  child: Row(
                    children: [
                      RoundKey(
                        icon: Icons.close,
                        label: l10n.commonClose,
                        size: 36,
                        tone: RoundKeyTone.light,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      Expanded(
                        child: Text(
                          l10n.detEdit,
                          textAlign: TextAlign.center,
                          style: StrumentoText.value.copyWith(
                            fontWeight: FontWeight.w600,
                            color: t.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                if (!_fixedKind) ...[
                  InstrumentSegments<String>(
                    value: _type,
                    onChanged: _setType,
                    options: [
                      (value: 'expense', label: l10n.commonExpense),
                      (value: 'income', label: l10n.commonIncome),
                    ],
                  ),
                  const SizedBox(height: 11),
                ],
                AddDisplay(
                  key: EditTransactionScreen.displayKey,
                  label: l10n.detAmount,
                  figure: shown == null
                      ? null
                      : (_type == 'income' ? '+$shown' : shown),
                  unit: currency.currencySymbol,
                  noFigure: '––$decimal––',
                  caption: _message == null
                      ? null
                      : (text: _message!, error: true),
                  lamp: false,
                ),
                const SizedBox(height: 11),
                DescriptionTile(
                  key: EditTransactionScreen.noteKey,
                  controller: _note,
                  focus: _noteFocus,
                  label: l10n.txNote,
                  error: _noteRefused && _note.text.trim().isEmpty
                      ? l10n.txEnterDescription
                      : null,
                  height: 82,
                ),
                const SizedBox(height: 12),
                if (!typing)
                  Keypad(
                    decimal: decimal,
                    onKey: _key,
                    showScan: false,
                    onScan: null,
                    onSave: _saving ? null : _save,
                    saveLabel: l10n.commonSave,
                    scanLabel: l10n.txScan,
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
