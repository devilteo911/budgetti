import 'dart:async';

import 'package:budgetti/core/add_rules.dart';
import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/bank_sync_service.dart'
    show learnedCategory;
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/discard_guard.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/keypad.dart';
import 'package:budgetti/core/widgets/instrument/lamp.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/core/widgets/instrument/segments.dart';
import 'package:budgetti/core/widgets/instrument/tile.dart';
import 'package:budgetti/features/transactions/transaction_detail_screen.dart';
import 'package:budgetti/features/transactions/widgets/add_panels.dart';
import 'package:budgetti/models/account.dart';
import 'package:budgetti/models/category.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

/// Opens the Aggiungi screen over everything, the bottom bar included.
/// [prefill] starts a new transaction from a draft (the inbox's edit-and-
/// approve), whose [onSave] replaces the plain insert and, with it, the detail
/// screen that follows a plain one.
Future<void> openAddTransaction(
  BuildContext context, {
  bool triggerScan = false,
  Transaction? prefill,
  Future<void> Function(Transaction)? onSave,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => AddTransactionScreen(
        triggerScan: triggerScan,
        prefill: prefill,
        onSave: onSave,
      ),
    ),
  );
}

/// What stands where the keypad is.
enum _Panel { keypad, category, account, toAccount }

/// Aggiungi: the amount on the display, a calculator keypad, the kind of movement
/// and five fields. A field that has more to choose from puts its panel in place
/// of the keypad; choosing closes it and the keypad is back.
class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({
    super.key,
    this.triggerScan = false,
    this.prefill,
    this.onSave,
    this.now,
  });

  /// What the tiles are called in tests.
  static const descriptionKey = Key('add-description');
  static const categoryKey = Key('add-category');
  static const accountKey = Key('add-account');
  static const toAccountKey = Key('add-to-account');
  static const dateKey = Key('add-date');
  static const displayKey = Key('add-display');

  final bool triggerScan;
  final Transaction? prefill;
  final Future<void> Function(Transaction)? onSave;

  /// The clock the date is said against; the real one unless a test fixes it.
  final DateTime? now;

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  static const _gap = 10.0;
  static const _rowGap = 12.0;
  static const _tileHeight = 82.0;

  final _picker = ImagePicker();
  final _description = TextEditingController();
  final _descriptionFocus = FocusNode();

  /// The amount as the keypad holds it, always with a dot ([pressAmountKey]).
  String _amount = '';
  String _type = 'expense';
  String? _category;
  late DateTime _date = _now;
  String? _accountId;
  String? _toAccountId;
  _Panel _panel = _Panel.keypad;

  bool _saving = false;
  bool _scanning = false;

  /// What the display says under the figure (a refused save, a failed scan).
  String? _message;
  bool _messageIsError = true;

  /// The fields a save refused, each drawn with its error until it is touched.
  final _refused = <String>{};

  /// The owner chose the category (or the draft arrived with one): the
  /// description no longer suggests one. A type switch re-arms it.
  late bool _categoryTouched =
      widget.prefill != null && (widget.prefill!.category.isNotEmpty);
  Timer? _suggestTimer;

  /// Only what was typed: the account and the category are filled in after the
  /// first frame, so counting them would make an untouched screen look dirty.
  String get _typed => '$_amount|${_description.text}';
  late String _openedWith;

  DateTime get _now => widget.now ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    final p = widget.prefill;
    if (p != null) {
      _amount = p.amount == 0 ? '' : amountEntryText(p.amount.abs());
      _description.text = p.description;
      _category = p.category.isEmpty ? null : p.category;
      _date = p.date;
      _type = p.type == 'transfer'
          ? 'transfer'
          : (p.amount > 0 ? 'income' : 'expense');
      _accountId = p.accountId.isEmpty ? null : p.accountId;
      _toAccountId = p.toAccountId;
    }
    _openedWith = _typed;
    _description.addListener(_onDescriptionChanged);
    // The keyboard takes the keypad's place, so an open panel gives way to it.
    _descriptionFocus.addListener(
      () => setState(() {
        if (_descriptionFocus.hasFocus) _panel = _Panel.keypad;
      }),
    );

    if (widget.triggerScan) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scan();
      });
    }
  }

  @override
  void dispose() {
    _suggestTimer?.cancel();
    _description.dispose();
    _descriptionFocus.dispose();
    super.dispose();
  }

  /// The account in use: the one chosen, else the default one. Read where it is
  /// shown and where it is saved, so a list that loads late still fills it in.
  String? _accountOf(List<Account> accounts) =>
      _accountId ??
      accounts
          .where((a) => a.isDefault)
          .followedBy(accounts)
          .map((a) => a.id)
          .firstOrNull;

  /// The category in use: the one chosen if it is still a category of this kind
  /// (a draft's may be gone: it is then defaulted like an unset one, so the owner
  /// never saves a name the tile does not show), else the one used last.
  String? _categoryOf(List<Category> categories) =>
      categories.any((c) => c.type == _type && c.name == _category)
      ? _category
      : defaultCategoryFor(_type, categories, _history());

  /// The ledger newest first, for the default and the hint; empty while it loads.
  List<Transaction> _history() =>
      ref.read(transactionsProvider(null)).value ?? const [];

  void _say(String text, {bool error = true}) => setState(() {
    _message = text;
    _messageIsError = error;
  });

  void _onDescriptionChanged() {
    _refused.remove('description');
    if (_message != null) _message = null;
    setState(() {});
    if (_categoryTouched || _type == 'transfer') return;
    _suggestTimer?.cancel();
    _suggestTimer = Timer(const Duration(milliseconds: 400), _suggestCategory);
  }

  /// Files a typed merchant where the owner filed it last time. Re-checks after
  /// the await: the owner may have picked a category, switched kind or kept
  /// typing while the ledger was read.
  Future<void> _suggestCategory() async {
    final typed = _description.text.trim();
    if (typed.isEmpty) return;
    final learned = await learnedCategory(
      ref.read(databaseProvider),
      typed,
      income: _type == 'income',
    );
    if (!mounted ||
        learned == null ||
        _categoryTouched ||
        _type == 'transfer' ||
        _description.text.trim() != typed) {
      return;
    }
    final categories = ref.read(categoriesProvider).value ?? const [];
    if (!categories.any((c) => c.type == _type && c.name == learned)) return;
    setState(() => _category = learned);
  }

  void _key(String key) => setState(() {
    _amount = pressAmountKey(_amount, key);
    _message = null;
  });

  void _open(_Panel panel) {
    _descriptionFocus.unfocus();
    setState(() => _panel = _panel == panel ? _Panel.keypad : panel);
  }

  void _setType(String type) => setState(() {
    _type = type;
    _message = null;
    _refused.clear();
    _panel = _Panel.keypad;
    _category = null;
    _categoryTouched = false;
  });

  Future<void> _scan() async {
    final image = await _picker.pickImage(source: ImageSource.camera);
    if (image == null || !mounted) return;
    setState(() => _scanning = true);
    try {
      final result = await ref
          .read(ocrServiceProvider)
          .recognizeReceipt(image.path);
      if (result.amount != null) _amount = amountEntryText(result.amount!);
      if (result.merchant != null) _description.text = result.merchant!;
      if (result.date != null) _date = result.date!;
      if (mounted) _say(context.l10n.txReceiptScanned, error: false);
    } catch (e) {
      if (mounted) _say(context.l10n.txOcrError(errorText(context, e)));
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Future<void> _pickDate() async {
    _descriptionFocus.unfocus();
    final now = _now;
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(now) ? now : _date,
      firstDate: DateTime(2020),
      lastDate: now,
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _submit() async {
    if (_saving) return;
    final amount = amountOf(_amount);
    final accountId = _accountOf(ref.read(accountsProvider).value ?? const []);
    final refused = <String>{
      if (_description.text.isEmpty) 'description',
      if (accountId == null) 'account',
      if (_type == 'transfer' &&
          (_toAccountId == null || _toAccountId == accountId))
        'toAccount',
    };
    setState(() {
      _message = null;
      _refused
        ..clear()
        ..addAll(refused);
    });
    // The tile of an account is too narrow to say what is wrong: it takes the lamp
    // colour and the display says it in full.
    final l10n = context.l10n;
    final message = amount <= 0
        ? l10n.txEnterAmount
        : refused.contains('account')
        ? l10n.txPleaseSelectWallet
        : refused.contains('toAccount')
        ? l10n.txPleaseSelectOtherWallet
        : null;
    if (message != null) _say(message);
    if (amount <= 0 || refused.isNotEmpty) return;

    final transaction = Transaction(
      id: const Uuid().v4(),
      accountId: accountId!,
      toAccountId: _type == 'transfer' ? _toAccountId : null,
      amount: _type == 'expense' ? -amount : amount,
      date: _date,
      description: _description.text,
      category: _type == 'transfer'
          ? 'Transfer'
          : (_categoryOf(ref.read(categoriesProvider).value ?? const []) ??
                'Uncategorized'),
      type: _type,
    );

    // Claim synchronously: without the flag a double tap fires two awaits,
    // each inserting its own row.
    setState(() => _saving = true);
    try {
      final onSave = widget.onSave;
      if (onSave != null) {
        await onSave(transaction);
      } else {
        await ref.read(financeServiceProvider).addTransaction(transaction);
      }
    } catch (e, st) {
      // Stay open, with what the owner typed, so the save can be retried.
      if (mounted) _say(context.l10n.txError(errorText(context, e, st)));
      return;
    } finally {
      if (mounted) setState(() => _saving = false);
    }

    if (!mounted) return;
    final navigator = Navigator.of(context);
    if (widget.onSave != null) {
      navigator.pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.txTransactionAdded)));
      return;
    }
    // The new movement opens on its own page, where the rest is set.
    navigator.pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => TransactionDetailScreen(
          transactions: [transaction],
          initialIndex: 0,
        ),
      ),
    );
  }

  /// "Lunedì 14 dicembre": the day the movement is booked on.
  String _dateLine(String locale) => toBeginningOfSentenceCase(
    DateFormat('EEEE d MMMM', locale).format(_date),
  )!;

  /// What the display says under the figure: a message first, else what the
  /// ledger knows of this merchant.
  ({String text, bool error})? _caption(NumberFormat currency) {
    final message = _message;
    if (message != null) return (text: message, error: _messageIsError);
    if (_type != 'expense') return null;
    // ponytail: scans the loaded ledger on every build (a keystroke); index by merchant if it ever lags.
    final typical = typicalSpend(_description.text, _history());
    if (typical == null) return null;
    return (
      text: context.l10n.addTypicalSpend(
        _description.text.trim(),
        wholeMoney(currency, typical.roundToDouble()),
      ),
      error: false,
    );
  }

  Widget _tile(Widget tile, {int flex = 1}) =>
      Expanded(flex: flex, child: tile);

  Widget _row(List<Widget> tiles) => Row(
    children: [
      for (var i = 0; i < tiles.length; i++) ...[
        if (i > 0) const SizedBox(width: _gap),
        tiles[i],
      ],
    ],
  );

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final currency = ref.watch(currencyProvider);
    final accounts = ref.watch(accountsProvider).value ?? const [];
    final allCategories = ref.watch(categoriesProvider).value ?? const [];
    final categories = allCategories.where((c) => c.type == _type).toList();
    final icons = ref.watch(categoryIconCacheProvider);
    ref.watch(transactionsProvider(null)); // the default and the hint read it
    final accountId = _accountOf(accounts);
    final categoryName = _categoryOf(allCategories);

    String accountName(String? id) =>
        accounts.where((a) => a.id == id).map((a) => a.name).firstOrNull ?? '—';
    final decimal = NumberFormat.decimalPattern(locale).symbols.DECIMAL_SEP;
    final shown = _amount.isEmpty ? null : _amount.replaceAll('.', decimal);
    final caption = _caption(currency);
    final transfer = _type == 'transfer';
    // The keyboard stands where the keypad is. Keyed on the keyboard, not on the
    // focus: Back closes the keyboard and leaves the field focused.
    final typing =
        _descriptionFocus.hasFocus &&
        MediaQuery.viewInsetsOf(context).bottom > 0;

    final categoryChosen = _panel == _Panel.category;
    final categoryTile = InstrumentTile(
      key: AddTransactionScreen.categoryKey,
      label: l10n.commonCategory,
      value: categoryName ?? '—',
      height: _tileHeight,
      chosen: categoryChosen,
      leading: categoryChosen || categoryName == null
          ? null
          : _CategoryDisc(icon: icons[categoryName] ?? Icons.category_outlined),
      onPressed: () => _open(_Panel.category),
    );
    final accountTile = InstrumentTile(
      key: AddTransactionScreen.accountKey,
      label: transfer ? l10n.txFrom : l10n.commonWallet,
      value: accountName(accountId),
      error: _refused.contains('account') ? l10n.txSelect : null,
      height: _tileHeight,
      chosen: _panel == _Panel.account,
      onPressed: () => _open(_Panel.account),
    );
    final dateTile = InstrumentTile(
      key: AddTransactionScreen.dateKey,
      label: l10n.commonDate,
      value: tileDate(
        _date,
        _now,
        today: l10n.movToday,
        yesterday: l10n.movYesterday,
        locale: locale,
      ),
      height: _tileHeight,
      onPressed: _pickDate,
    );

    return DiscardGuard(
      isDirty: () => _typed != _openedWith,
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
                      const SizedBox(width: 21),
                      SizedBox(
                        width: 246,
                        child: InstrumentSegments<String>(
                          value: _type,
                          onChanged: _setType,
                          options: [
                            (value: 'expense', label: l10n.commonExpense),
                            (value: 'income', label: l10n.commonIncome),
                            (value: 'transfer', label: l10n.commonTransfer),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                _AddDisplay(
                  key: AddTransactionScreen.displayKey,
                  label: _dateLine(locale),
                  figure: shown == null
                      ? null
                      : (_type == 'income' ? '+$shown' : shown),
                  unit: currency.currencySymbol,
                  noFigure: '––$decimal––',
                  caption: caption,
                ),
                const SizedBox(height: 11),
                _row([
                  _tile(
                    _DescriptionTile(
                      key: AddTransactionScreen.descriptionKey,
                      controller: _description,
                      focus: _descriptionFocus,
                      label: l10n.addDescription,
                      error: _refused.contains('description')
                          ? l10n.txEnterDescription
                          : null,
                      height: _tileHeight,
                    ),
                    flex: transfer ? 1 : 237,
                  ),
                  if (!transfer) _tile(categoryTile, flex: 114),
                ]),
                const SizedBox(height: _rowGap),
                _row([
                  _tile(accountTile),
                  if (transfer)
                    _tile(
                      InstrumentTile(
                        key: AddTransactionScreen.toAccountKey,
                        label: l10n.txTo,
                        value: accountName(_toAccountId),
                        error: _refused.contains('toAccount')
                            ? l10n.txSelect
                            : null,
                        height: _tileHeight,
                        chosen: _panel == _Panel.toAccount,
                        onPressed: () => _open(_Panel.toAccount),
                      ),
                    ),
                  _tile(dateTile),
                  // The split opens with its knob (#69): until then it is off.
                  if (_type == 'expense')
                    _tile(
                      InstrumentTile(
                        label: l10n.addSplit,
                        value: l10n.addSplitNo,
                        height: _tileHeight,
                      ),
                    ),
                ]),
                const SizedBox(height: _rowGap),
                if (typing)
                  const SizedBox.shrink()
                else
                  switch (_panel) {
                    _Panel.keypad => Keypad(
                      decimal: decimal,
                      onKey: _key,
                      onScan: _scanning ? null : _scan,
                      onSave: _saving ? null : _submit,
                      saveLabel: l10n.commonSave,
                      scanLabel: l10n.txScan,
                      backLabel: l10n.addBackspace,
                    ),
                    _Panel.category => CategoryPanel(
                      categories: categories,
                      icons: icons,
                      selected: categoryName,
                      onPicked: (c) => setState(() {
                        _category = c.name;
                        _categoryTouched = true;
                        _panel = _Panel.keypad;
                      }),
                    ),
                    _Panel.account || _Panel.toAccount => AccountPanel(
                      accounts: accounts,
                      selectedId: _panel == _Panel.account
                          ? accountId
                          : _toAccountId,
                      currency: currency,
                      onPicked: (a) => setState(() {
                        if (_panel == _Panel.account) {
                          _accountId = a.id;
                          _refused.remove('account');
                        } else {
                          _toAccountId = a.id;
                          _refused.remove('toAccount');
                        }
                        _panel = _Panel.keypad;
                      }),
                    ),
                  },
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The display of the board: the day, the amount big with the amber caret, the
/// currency at its foot, a hairline and what the screen has to say (a refusal, or
/// what the ledger knows). 200 high whatever the caption: the caption is anchored
/// at the foot and the amount stands above it. No [figure] is dashes, never a zero.
/// ponytail: the numbers are measured on `Aggiungi3.png`; the shared
/// `InstrumentDisplay` has other proportions (a 62 figure, no hairline, no caption).
/// Fold the two when a third screen wants this one's, not before.
class _AddDisplay extends StatelessWidget {
  const _AddDisplay({
    super.key,
    required this.label,
    required this.figure,
    required this.unit,
    required this.noFigure,
    required this.caption,
  });

  final String label;
  final String? figure;
  final String unit;

  /// What stands for no amount yet, with the separator of the language.
  final String noFigure;
  final ({String text, bool error})? caption;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final soft = StrumentoText.label.copyWith(color: t.soft);
    final style = StrumentoText.figureSheet.copyWith(
      fontSize: 72,
      letterSpacing: -3.6,
      height: 1,
      color: figure == null ? t.soft.withValues(alpha: 0.35) : t.ink,
    );
    final c = caption;
    return MergeSemantics(
      child: SizedBox(
        height: 200,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: t.screen,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(label, style: soft)),
                    const Lamp(on: true),
                  ],
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 2, bottom: 9),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // A long amount shrinks to the room it has.
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    figure ?? noFigure,
                                    maxLines: 1,
                                    style: style,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 12),
                                    child: ColoredBox(
                                      color: t.amber,
                                      child: const SizedBox(
                                        width: 2,
                                        height: 52,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              unit,
                              style: StrumentoText.name.copyWith(
                                fontSize: 24,
                                color: t.soft,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                ColoredBox(
                  color: t.ink.withValues(alpha: 0.1),
                  child: const SizedBox(height: 1, width: double.infinity),
                ),
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 17),
                  child: Text(
                    c?.text ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: soft.copyWith(
                      color: c != null && c.error ? t.lampText : t.soft,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The category's icon on a dark disc, where its tile's label would be.
class _CategoryDisc extends StatelessWidget {
  const _CategoryDisc({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(shape: BoxShape.circle, color: t.keyFace),
      child: SizedBox.square(
        dimension: 32,
        child: Icon(icon, size: 16, color: t.onKey),
      ),
    );
  }
}

/// The description: a tile with its label and a field that looks like its value.
/// The keyboard it raises takes the keypad's place; Done puts the keypad back.
class _DescriptionTile extends StatelessWidget {
  const _DescriptionTile({
    super.key,
    required this.controller,
    required this.focus,
    required this.label,
    required this.height,
    this.error,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final String label;
  final double height;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final border = error != null
        ? Border.all(color: t.lamp, width: 1.5)
        : focus.hasFocus
        ? Border.all(color: t.ink, width: 2)
        : null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: focus.requestFocus,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.tile,
          borderRadius: BorderRadius.circular(22),
          border: border,
        ),
        child: SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label, style: StrumentoText.label.copyWith(color: t.soft)),
                TextField(
                  controller: controller,
                  focusNode: focus,
                  textInputAction: TextInputAction.done,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 1,
                  cursorColor: t.amber,
                  style: StrumentoText.value.copyWith(color: t.ink),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    filled: false,
                    // A refused save says what is missing where the value goes.
                    hintText: error,
                    hintStyle: StrumentoText.detail.copyWith(color: t.lampText),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
