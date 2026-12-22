import 'dart:math' as math;

import 'package:budgetti/core/add_rules.dart';
import 'package:budgetti/core/detail_rules.dart';
import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/choice_sheet.dart';
import 'package:budgetti/core/widgets/instrument/confirm_sheet.dart';
import 'package:budgetti/core/widgets/instrument/dials.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/pressable.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/core/widgets/instrument/tile.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/features/installments/plan_text.dart';
import 'package:budgetti/features/transactions/edit_transaction_screen.dart';
import 'package:budgetti/features/transactions/widgets/add_panels.dart';
import 'package:budgetti/features/transactions/widgets/add_parts.dart';
import 'package:budgetti/features/transactions/widgets/detail_parts.dart';
import 'package:budgetti/features/transactions/widgets/detail_sheets.dart';
import 'package:budgetti/features/transactions/widgets/receivable_badge.dart';
import 'package:budgetti/models/account.dart';
import 'package:budgetti/models/installment.dart';
import 'package:budgetti/models/piva.dart' show PivaCommitment, itemName;
import 'package:budgetti/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// One transaction as the Dettaglio board draws it. Every tile changes the value
/// and saves at once; the shared expense, the rata, the tags and the
/// reimbursement are attached from here. [onTransactionUpdated] hands the saved
/// row back to the pager, which holds its own copy.
class TransactionPage extends ConsumerStatefulWidget {
  const TransactionPage({
    super.key,
    required this.transaction,
    required this.onTransactionUpdated,
    required this.pager,
    required this.pagingLocked,
    this.now,
  });

  static const displayKey = Key('detail-display');
  static const deleteKey = Key('detail-delete');
  static const categoryKey = Key('detail-category');
  static const accountKey = Key('detail-account');
  static const toAccountKey = Key('detail-to-account');
  static const swapKey = Key('detail-swap');
  static const dateKey = Key('detail-date');
  static const splitKey = Key('detail-split');
  static const reimbursesKey = Key('detail-reimburses');
  static const linkKey = Key('detail-link');
  static const changeLinkKey = Key('detail-change-link');
  static const giveUpKey = Key('detail-give-up');
  static const rataKey = Key('detail-rata');
  static const taxKey = Key('detail-tax');
  static const planKey = Key('detail-plan');
  static const openPlanKey = Key('detail-open-plan');
  static const unlinkPlanKey = Key('detail-unlink-plan');
  static const shareBarKey = Key('detail-share-bar');
  static Key unlinkKey(String incomeId) => ValueKey('detail-unlink-$incomeId');
  static Key tagKey(String name) => ValueKey('detail-tag-$name');

  final Transaction transaction;
  final ValueChanged<Transaction> onTransactionUpdated;

  /// The foot of the page: where this one stands among the others.
  final Widget pager;

  /// Set while a dial is open: a finger turning it must not turn the page.
  final ValueNotifier<bool> pagingLocked;
  final DateTime? now;

  @override
  ConsumerState<TransactionPage> createState() => _TransactionPageState();
}

enum _Panel { category, account, toAccount, date, split, reimburses }

class _TransactionPageState extends ConsumerState<TransactionPage> {
  static const _gap = 10.0;
  static const _rowGap = 12.0;
  static const _tileHeight = 82.0;

  _Panel? _panel;

  /// What the open date panel and split panel work on: saved by Fatto.
  late DateTime _date = _tx.date;
  int _people = 1;
  int _offered = 0;
  bool _all = false;

  /// A knob turned since *Dividi* opened. A share typed by hand matches no knob
  /// position, so *Fatto* writes only what was turned.
  bool _splitTouched = false;

  /// The row as the ledger has it now: what the pager holds, with the columns
  /// that other pages write (the share, the link, the plan) read live, so a save
  /// from here never writes an old one back over a link made on the expense's page.
  /// ponytail: the other columns come from the pager's copy; the same row open on
  /// two pages (an income's expense, also in the list) can still overwrite them.
  Transaction get _tx {
    final t = widget.transaction;
    var live = t;
    final shares = ref.read(shareTransactionsProvider).value;
    if (shares != null) {
      final row = shares.where((x) => x.id == t.id).firstOrNull;
      final link = row?.reimbursesId ?? '';
      live = live.copyWith(
        othersShare: row?.othersShare ?? 0,
        reimbursesId: link.isEmpty ? null : link,
        clearReimburses: link.isEmpty,
      );
    }
    final plans = ref.read(installmentTransactionsProvider).value;
    if (plans != null) {
      final plan = plans.where((x) => x.id == t.id).firstOrNull?.installmentId;
      live = live.copyWith(
        installmentId: (plan ?? '').isEmpty ? null : plan,
        clearInstallment: (plan ?? '').isEmpty,
      );
    }
    final taxes = ref.read(pivaTransactionsProvider).value;
    if (taxes != null) {
      final tax = taxes.where((x) => x.id == t.id).firstOrNull?.taxCommitmentId;
      live = live.copyWith(
        taxCommitmentId: tax,
        clearTaxCommitment: tax == null,
      );
    }
    return live;
  }

  /// The ledger's 12 months, which the reimbursements to link are looked for in.
  /// ponytail: an income older than that is linked from its own page.
  List<Transaction> get _window =>
      ref.read(transactionsProvider(null)).value ?? const [];
  DateTime get _now => widget.now ?? DateTime.now();

  @override
  void dispose() {
    widget.pagingLocked.value = false;
    super.dispose();
  }

  void _open(_Panel panel) => setState(() {
    if (_panel == panel) return _close();
    _panel = panel;
    if (panel == _Panel.date) _date = _tx.date;
    if (panel == _Panel.split) {
      _splitTouched = false;
      final guess = inferSplit(_tx.amount, _tx.othersShare);
      _people = guess?.people ?? 1;
      _offered = guess?.offered ?? 0;
      _all = guess?.all ?? false;
    }
    widget.pagingLocked.value = panel == _Panel.date || panel == _Panel.split;
  });

  void _close() {
    _panel = null;
    widget.pagingLocked.value = false;
  }

  void _say(String message, {VoidCallback? undo}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        // above the pager's keys, so the next touch is not under it
        instrumentToast(context, message, undo: undo, clearance: 96),
      );
  }

  /// Runs a write; a failure is said on the spot, in words.
  Future<bool> _guard(Future<void> Function() write) async {
    try {
      await write();
      return true;
    } catch (e, st) {
      if (mounted) _say(context.l10n.txError(errorText(context, e, st)));
      return false;
    }
  }

  /// Persist an edit. The lists that show this row are live queries and hear of
  /// it by themselves; the pager holds its own copy, hence the callback. A
  /// transfer into its own account is refused here, in the editor's words.
  Future<void> _save(Transaction updated) async {
    if (!mounted) return;
    if (updated.type == 'transfer' &&
        updated.toAccountId == updated.accountId) {
      _say(context.l10n.txPleaseSelectOtherWallet);
      return;
    }
    final finance = ref.read(financeServiceProvider);
    if (await _guard(() => finance.updateTransaction(updated)) && mounted) {
      widget.onTransactionUpdated(updated);
    }
  }

  /// Links [income] to the shared expense [expenseId], or unlinks it (null),
  /// and says so with a way back.
  Future<void> _link(Transaction income, String? expenseId) async {
    final finance = ref.read(financeServiceProvider);
    final l10n = context.l10n;
    final before = income.reimbursesId;
    if (!await _guard(() => finance.linkReimbursement(income.id, expenseId)) ||
        !mounted) {
      return;
    }
    _linked(income, expenseId);
    _say(
      expenseId == null ? l10n.detUnlinked : l10n.detLinked,
      undo: () async {
        await finance.linkReimbursement(income.id, before);
        if (mounted) _linked(income, before);
      },
    );
  }

  /// The page's own row follows when it is the income that was (un)linked.
  void _linked(Transaction income, String? expenseId) {
    if (income.id != _tx.id) return;
    widget.onTransactionUpdated(
      (expenseId ?? '').isEmpty
          ? _tx.copyWith(clearReimburses: true)
          : _tx.copyWith(reimbursesId: expenseId),
    );
  }

  Future<void> _linkSheet(double outstanding) async {
    final currency = ref.read(currencyProvider);
    final accounts = ref.read(accountsProvider).value ?? const <Account>[];
    final picked = await showLinkReimbursementSheet(
      context,
      outstanding: outstanding,
      incomes: _window,
      currency: currency,
      accountName: (id) => _accountName(accounts, id),
      now: _now,
    );
    if (picked == null || !mounted) return;
    final income = _window.where((t) => t.id == picked).firstOrNull;
    if (income != null) {
      await _link(income, _tx.id);
    }
  }

  Future<void> _giveUp(List<Transaction> rows) async {
    // Not loaded yet: without the reimbursements received, the share written
    // would be 0 (the same guard as `confirmWriteOff`).
    if (!ref.read(shareTransactionsProvider).hasValue) return;
    final currency = ref.read(currencyProvider);
    final yes = await showGiveUpSheet(
      context,
      preview: giveUpPreview(_tx, rows),
      title: reimburseTitle(_tx),
      currency: currency,
    );
    if (!yes || !mounted) return;
    await _save(_tx.copyWith(othersShare: writeOffShare(_tx, rows)));
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final currency = ref.read(currencyProvider);
    final finance = ref.read(financeServiceProvider);
    final yes = await showConfirmSheet(
      context,
      title: l10n.movDeleteTitle(1),
      body: l10n.movDeleteBody(
        reimburseTitle(_tx),
        '${_tx.amount < 0 ? '−' : ''}${currency.format(_tx.amount.abs())}',
      ),
      cancelLabel: l10n.commonCancel,
      confirmLabel: l10n.commonDelete,
    );
    if (!yes || !mounted) return;
    if (await _guard(() => finance.deleteTransactions([_tx.id])) && mounted) {
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _edit() async {
    final edited = await Navigator.of(context).push<Transaction>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => EditTransactionScreen(transaction: _tx),
      ),
    );
    if (edited != null && mounted) widget.onTransactionUpdated(edited);
  }

  Future<void> _pickPlan(List<Installment> plans) async {
    final id = await showPlanPickerSheet(
      context,
      plans: plans,
      currency: ref.read(currencyProvider),
    );
    if (id == null || !mounted) return;
    await _setPlan(id);
  }

  Future<void> _setPlan(String? planId) async {
    final finance = ref.read(financeServiceProvider);
    if (await _guard(
          () => finance.linkTransactionToInstallment(_tx.id, planId),
        ) &&
        mounted) {
      widget.onTransactionUpdated(
        planId == null
            ? _tx.copyWith(clearInstallment: true)
            : _tx.copyWith(installmentId: planId),
      );
    }
  }

  Widget _tile(Widget tile) => Expanded(child: tile);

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
    final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final icons = ref.watch(categoryIconCacheProvider);
    final shareRows = ref.watch(shareTransactionsProvider).value ?? const [];
    ref.watch(installmentTransactionsProvider); // read by _tx
    final hasTags = (ref.watch(tagsProvider).value ?? const []).isNotEmpty;
    ref.watch(transactionsProvider(null)); // kept alive for the link sheet
    final tx = _tx;
    final transfer = tx.type == 'transfer';
    final income = tx.isIncome;
    final shared = tx.isExpense && tx.othersShare > 0;
    // The raw, unwindowed rows: a reimbursement can be arbitrarily old.
    final Receivable? r = shared ? receivable(tx, shareRows) : null;
    final linked = income && (tx.reimbursesId ?? '').isNotEmpty;
    final expenseOfLink = linked
        ? shareRows.where((e) => e.id == tx.reimbursesId).firstOrNull
        : null;
    String accountName(String? id) => _accountName(accounts, id);
    String? balanceOf(String? id) {
      final a = accounts.where((a) => a.id == id).firstOrNull;
      return a == null
          ? null
          : l10n.detBalance(wholeMoney(currency, a.balance));
    }

    String day(DateTime d) =>
        toBeginningOfSentenceCase(DateFormat('EEEE d MMMM', locale).format(d))!;

    final title = transfer
        ? l10n.commonTransfer
        : income
        ? l10n.commonIncome
        : shared
        ? l10n.detShared
        : l10n.commonExpense;
    final sign = income ? '+' : (transfer ? '' : '−');
    final parts = r == null ? null : shareParts(tx, r);

    final display = Semantics(
      button: true,
      label: l10n.detEdit,
      child: Pressable(
        key: TransactionPage.displayKey,
        onPressed: _edit,
        pressedScale: 0.99,
        builder: (context, pressed) => InstrumentDisplay(
          label: accountName(tx.accountId),
          figure: '$sign${plainMoney(currency, tx.amount.abs())}',
          unit: currency.currencySymbol,
          title: reimburseTitle(tx),
          caption: linked ? l10n.detNotIncome : day(tx.date),
          figureStyle: StrumentoText.figureHero,
          footer: parts == null
              ? null
              : Column(
                  children: [
                    KeyedSubtree(
                      key: TransactionPage.shareBarKey,
                      child: ShareBar(parts: parts),
                    ),
                    const SizedBox(height: 12),
                    ShareLegend(
                      parts: parts,
                      currency: currency,
                      yours: l10n.detYours,
                      received: l10n.detReceived,
                      missing: l10n.detMissing,
                    ),
                  ],
                ),
        ),
      ),
    );

    final categoryName = tx.category;
    final categoryTile = InstrumentTile(
      key: TransactionPage.categoryKey,
      label: l10n.commonCategory,
      value: categoryName,
      height: _tileHeight,
      chosen: _panel == _Panel.category,
      adornment: IconDisc(icon: icons[categoryName] ?? Icons.category_outlined),
      onPressed: () => _open(_Panel.category),
    );
    final accountTile = InstrumentTile(
      key: TransactionPage.accountKey,
      label: transfer ? l10n.txFrom : l10n.commonWallet,
      value: accountName(tx.accountId),
      height: _tileHeight,
      chosen: _panel == _Panel.account,
      adornment: transfer
          ? null
          : const IconDisc(icon: Icons.credit_card_outlined),
      onPressed: () => _open(_Panel.account),
    );
    final dateTile = InstrumentTile(
      key: TransactionPage.dateKey,
      label: l10n.commonDate,
      value: DateFormat('d MMMM', locale).format(tx.date),
      height: _tileHeight,
      chosen: _panel == _Panel.date,
      adornment: const TickGlyph(),
      onPressed: () => _open(_Panel.date),
    );
    final guess = shared ? inferSplit(tx.amount, tx.othersShare) : null;
    final splitTile = InstrumentTile(
      key: TransactionPage.splitKey,
      label: l10n.addSplit,
      value: !shared
          ? l10n.addSplitNo
          : guess == null
          ? l10n.detOthers(currency.format(tx.othersShare))
          : guess.all
          ? l10n.addSplitAll
          : guess.offered > 0
          ? l10n.detSplitOffer(guess.people, guess.offered)
          : l10n.addSplitIn(guess.people),
      height: _tileHeight,
      chosen: _panel == _Panel.split,
      adornment: KnobGlyph(count: guess?.people ?? 1, lit: shared),
      onPressed: () => _open(_Panel.split),
    );
    final reimbursesTile = InstrumentTile(
      key: TransactionPage.reimbursesKey,
      label: l10n.txPaysBack,
      value: l10n.addSplitNo,
      height: _tileHeight,
      chosen: _panel == _Panel.reimburses,
      onPressed: () => _open(_Panel.reimburses),
    );
    final repaid = expenseOfLink == null
        ? null
        : receivable(expenseOfLink, shareRows);

    final tiles = <Widget>[
      if (transfer) ...[
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            _row([
              _tile(
                _EndTile(
                  key: TransactionPage.accountKey,
                  label: l10n.txFrom,
                  value: accountName(tx.accountId),
                  balance: balanceOf(tx.accountId),
                  alignEnd: false,
                  chosen: _panel == _Panel.account,
                  onPressed: () => _open(_Panel.account),
                ),
              ),
              _tile(
                _EndTile(
                  key: TransactionPage.toAccountKey,
                  label: l10n.txTo,
                  value: accountName(tx.toAccountId),
                  balance: balanceOf(tx.toAccountId),
                  alignEnd: true,
                  chosen: _panel == _Panel.toAccount,
                  onPressed: () => _open(_Panel.toAccount),
                ),
              ),
            ]),
            RoundKey(
              key: TransactionPage.swapKey,
              icon: Icons.swap_horiz,
              label: l10n.detSwap,
              size: 36,
              onPressed: tx.toAccountId == null
                  ? null
                  : () => _save(
                      tx.copyWith(
                        accountId: tx.toAccountId,
                        toAccountId: tx.accountId,
                      ),
                    ),
            ),
          ],
        ),
        const SizedBox(height: _rowGap),
        _row([_tile(dateTile)]),
      ] else if (linked) ...[
        _RepaidTile(
          key: TransactionPage.reimbursesKey,
          label: l10n.txPaysBack,
          value: expenseOfLink == null
              ? l10n.txLinkedMissing
              : reimburseTitle(expenseOfLink),
          line: repaid == null
              ? null
              : l10n.detRepaidOf(
                  DateFormat('d MMMM', locale).format(expenseOfLink!.date),
                  plainMoney(currency, repaid.received),
                  plainMoney(currency, repaid.owed),
                ),
          progress: repaid == null || repaid.owed <= 0
              ? 0
              : (repaid.received / repaid.owed).clamp(0, 1).toDouble(),
          // A link to an expense that is gone can only be taken off (or moved).
          onPressed: expenseOfLink == null
              ? () => _open(_Panel.reimburses)
              : () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        _OpenedExpense(expense: expenseOfLink, now: widget.now),
                  ),
                ),
          onChange: () => _open(_Panel.reimburses),
          changeLabel: l10n.txNotAReimbursement,
        ),
        const SizedBox(height: _rowGap),
        _row([_tile(accountTile), _tile(dateTile)]),
        const SizedBox(height: _rowGap),
        _row([_tile(categoryTile)]),
      ] else ...[
        _row([_tile(categoryTile), _tile(accountTile)]),
        const SizedBox(height: _rowGap),
        _row([_tile(dateTile), _tile(income ? reimbursesTile : splitTile)]),
      ],
    ];

    final wanted = income ? 'income' : 'expense';
    final panel = switch (_panel) {
      null => null,
      _Panel.category => CategoryPanel(
        categories: [
          for (final c in categories)
            if (c.type == wanted) c,
        ],
        icons: icons,
        selected: categoryName,
        onPicked: (c) {
          setState(_close);
          _save(tx.copyWith(category: c.name));
        },
      ),
      _Panel.account || _Panel.toAccount => AccountPanel(
        accounts: accounts,
        selectedId: _panel == _Panel.account ? tx.accountId : tx.toAccountId,
        currency: currency,
        onPicked: (a) {
          final from = _panel == _Panel.account;
          setState(_close);
          _save(
            from
                ? tx.copyWith(accountId: a.id)
                : tx.copyWith(toAccountId: a.id),
          );
        },
      ),
      _Panel.date => DatePanel(
        date: _date,
        now: _now,
        first: DateTime(2020),
        locale: locale,
        onChanged: (d) => setState(() => _date = d),
        onDone: () {
          final moved = _date;
          setState(_close);
          if (!DateUtils.isSameDay(moved, tx.date)) {
            _save(tx.copyWith(date: moved));
          }
        },
      ),
      _Panel.split => SplitPanel(
        people: _people,
        offered: _offered,
        all: _all,
        onPeople: (n) => setState(() {
          _splitTouched = true;
          _people = n;
          _all = false;
          _offered = clampOffered(_offered, n);
        }),
        onOffered: (k) => setState(() {
          _splitTouched = true;
          _offered = k;
        }),
        onAll: () => setState(() {
          _splitTouched = true;
          _all = !_all;
        }),
        onDone: () {
          final share = othersShareOf(
            tx.amount.abs(),
            _people,
            offered: _offered,
            all: _all,
          );
          setState(_close);
          if (_splitTouched && share != tx.othersShare) {
            _save(tx.copyWith(othersShare: share));
          }
        },
      ),
      _Panel.reimburses => ReimbursePanel(
        expenses: [
          for (final e in shareRows)
            if (e.isExpense && e.othersShare > 0) e,
        ],
        receivables: ref.watch(receivablesProvider).value,
        currency: currency,
        locale: locale,
        selectedId: tx.reimbursesId,
        onPicked: (expense) {
          setState(_close);
          _link(tx, expense?.id);
        },
      ),
    };

    return SafeArea(
      bottom: false,
      // The sheet runs down to the foot of the screen whatever it holds, so the
      // page is a scroll view whose last sliver fills what is left.
      child: CustomScrollView(
        // A dial is turned with a finger: the page must not take the drag.
        physics: _panel == _Panel.date || _panel == _Panel.split
            ? const NeverScrollableScrollPhysics()
            : null,
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: InstrumentHeader(
                    title: title,
                    trailing: RoundKey(
                      key: TransactionPage.deleteKey,
                      icon: Icons.delete_outline,
                      label: l10n.commonDelete,
                      size: 36,
                      tone: RoundKeyTone.light,
                      onPressed: _delete,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: display,
                ),
                const SizedBox(height: 11),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Column(children: tiles),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: panel != null
                ? Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: panel,
                    ),
                  )
                : _Sheet(
                    pager: widget.pager,
                    children: [
                      if (r != null)
                        ..._reimbursements(
                          shareRows,
                          r,
                          accounts,
                          currency,
                          locale,
                        ),
                      ..._tags(),
                      if (tx.isExpense)
                        ..._rata(currency, rule: r != null || hasTags),
                      if (tx.isExpense) ..._tax(currency, locale),
                      if (transfer)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            l10n.detTransferNote,
                            style: StrumentoText.detail.copyWith(color: t.soft),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  List<Widget> _reimbursements(
    List<Transaction> shareRows,
    Receivable r,
    List<Account> accounts,
    NumberFormat currency,
    String locale,
  ) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final incomes = [
      for (final i in shareRows)
        if (i.isIncome && i.reimbursesId == _tx.id) i,
    ]..sort((a, b) => a.date.compareTo(b.date));
    final owed = stillOwed(r);
    return [
      _SectionTitle(l10n.detReimbursements),
      for (final i in incomes)
        _ReimbursementRow(
          income: i,
          subtitle:
              '${_accountName(accounts, i.accountId)}, '
              '${DateFormat('d MMMM', locale).format(i.date)}',
          amount: '+${plainMoney(currency, i.amount)}',
          unlinkLabel: '${l10n.txUnlink}, ${reimburseTitle(i)}',
          onUnlink: () => _link(i, null),
        ),
      if (shareParts(_tx, r).surplus > 0)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(
            receivableBadge(l10n, currency, r),
            style: StrumentoText.detail.copyWith(color: t.soft),
          ),
        ),
      const SizedBox(height: 14),
      Row(
        children: [
          Expanded(
            child: BarButton(
              key: TransactionPage.linkKey,
              label: l10n.txAttach,
              tone: BarButtonTone.dark,
              wide: true,
              onPressed: () => _linkSheet(r.outstanding),
            ),
          ),
          if (owed) ...[
            const SizedBox(width: 8),
            Expanded(
              child: BarButton(
                key: TransactionPage.giveUpKey,
                label: l10n.txGiveUpRest,
                tone: BarButtonTone.secondary,
                onSheet: true,
                wide: true,
                onPressed: () => _giveUp(shareRows),
              ),
            ),
          ],
        ],
      ),
      const SizedBox(height: 18),
    ];
  }

  List<Widget> _tags() {
    final tags = ref.watch(tagsProvider).value ?? const [];
    if (tags.isEmpty) return const [];
    return [
      _SectionTitle(context.l10n.commonTags),
      Wrap(
        spacing: 8,
        children: [
          for (final tag in tags)
            DetailChip(
              key: TransactionPage.tagKey(tag.name),
              label: tag.name,
              on: _tx.tags.contains(tag.name),
              onPressed: () {
                final on = _tx.tags.contains(tag.name);
                _save(
                  _tx.copyWith(
                    tags: on
                        ? [
                            for (final x in _tx.tags)
                              if (x != tag.name) x,
                          ]
                        : [..._tx.tags, tag.name],
                  ),
                );
              },
            ),
        ],
      ),
      const SizedBox(height: 10),
    ];
  }

  /// The tax commitment this expense pays, in full or in part: only for an owner
  /// with a Partita IVA (no profile, no calendar, no row).
  List<Widget> _tax(NumberFormat currency, String locale) {
    // the link is read live in `_tx`
    ref.watch(pivaTransactionsProvider);
    final all = ref.watch(pivaDeadlinesProvider);
    if (all.isEmpty) return const [];
    final l10n = context.l10n;
    final linked = _tx.taxCommitmentId;
    final current = all.where((c) => c.key == linked).firstOrNull;
    return [
      _RataRow(
        key: TransactionPage.taxKey,
        label: l10n.txTaxDeadline,
        value: current == null ? l10n.txTaxNone : itemName(current),
        onPressed: () async {
          final open = [
            for (final c in all)
              if (c.remaining > 0 || c.key == linked) c,
          ];
          int away(PivaCommitment c) =>
              (c.dueDate ?? _now).difference(_tx.date).inDays.abs();
          open.sort((a, b) {
            final d = away(a).compareTo(away(b));
            return d != 0 ? d : a.key.compareTo(b.key);
          });
          final picked = await showChoiceSheet(
            context,
            title: l10n.txTaxPick,
            noneLabel: l10n.txTaxNone,
            selectedId: current?.key,
            options: [
              for (final c in open)
                ChoiceOption(
                  id: c.key,
                  title: c.label,
                  subtitle: c.dueDate == null
                      ? null
                      : DateFormat('d MMMM y', locale).format(c.dueDate!),
                  amount: plainMoney(currency, c.remaining),
                ),
            ],
          );
          if (picked == null || !mounted) return;
          final finance = ref.read(financeServiceProvider);
          await _guard(
            () => finance.linkTransactionToCommitment(_tx.id, picked.id),
          );
        },
      ),
    ];
  }

  List<Widget> _rata(NumberFormat currency, {required bool rule}) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final plans =
        ref.watch(installmentsProvider).value ?? const <Installment>[];
    final plan = plans.where((p) => p.id == _tx.installmentId).firstOrNull;
    if (plan == null) {
      return [
        if (rule) const _Hairline(),
        _RataRow(
          key: TransactionPage.rataKey,
          label: l10n.txInstallment,
          value: l10n.detNotInstallment,
          onPressed: () => _pickPlan(plans),
        ),
      ];
    }
    final linked =
        (ref.watch(installmentTransactionsProvider).value ?? const [])
            .where((x) => x.installmentId == plan.id)
            .length;
    final paid = plan.paidCount(_now);
    return [
      const SizedBox(height: 6),
      Padding(
        key: TransactionPage.planKey,
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.detPlanTitle(plan.description),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: StrumentoText.value.copyWith(
                      color: t.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    planFigures(l10n, currency, plan, _now),
                    textAlign: TextAlign.end,
                    style: StrumentoText.label.copyWith(color: t.soft),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            RataTicksBar(
              ticks: rataTicks(
                count: plan.paymentCount,
                paid: plan.duePayments(_now),
                linked: linked,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              withDown(
                l10n,
                plan,
                l10n.detPlanProgress(paid, plan.installmentCount, linked),
              ),
              style: StrumentoText.detail.copyWith(color: t.ink),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: BarButton(
                    key: TransactionPage.openPlanKey,
                    label: l10n.detOpenPlan,
                    tone: BarButtonTone.dark,
                    wide: true,
                    onPressed: () => context.push('/installments'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: BarButton(
                    key: TransactionPage.unlinkPlanKey,
                    label: l10n.txUnlink,
                    tone: BarButtonTone.secondary,
                    onSheet: true,
                    wide: true,
                    onPressed: () => _setPlan(null),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ];
  }
}

/// The page of the expense a reimbursement pays back, opened from the income.
/// An account's name by id; a dash for one that is gone.
String _accountName(List<Account> accounts, String? id) =>
    accounts.where((a) => a.id == id).map((a) => a.name).firstOrNull ?? '—';

class _OpenedExpense extends StatefulWidget {
  const _OpenedExpense({required this.expense, this.now});

  final Transaction expense;
  final DateTime? now;

  @override
  State<_OpenedExpense> createState() => _OpenedExpenseState();
}

class _OpenedExpenseState extends State<_OpenedExpense> {
  late Transaction _expense = widget.expense;
  final _locked = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _locked.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: StrumentoTokens.of(context).body,
    body: TransactionPage(
      transaction: _expense,
      onTransactionUpdated: (t) => setState(() => _expense = t),
      pager: const SizedBox(height: 24),
      pagingLocked: _locked,
      now: widget.now,
    ),
  );
}

/// The white sheet under the tiles, as far down as the screen goes: the
/// reimbursements, the tags, the rata and, at its foot, the pager.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.children, required this.pager});

  final List<Widget> children;
  final Widget pager;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final bottom = math.max(16.0, MediaQuery.viewPaddingOf(context).bottom);
    // Nothing to put on a sheet (no tag, no plan): the pager stands on the page.
    if (children.isEmpty) {
      return Padding(
        padding: EdgeInsets.fromLTRB(14, 0, 14, bottom),
        child: Column(children: [const Spacer(), pager]),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.sheet,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(22, 20, 22, bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...children,
            const Expanded(child: SizedBox(height: 8)),
            pager,
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      text,
      style: StrumentoText.value.copyWith(
        color: StrumentoTokens.of(context).ink,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _Hairline extends StatelessWidget {
  const _Hairline();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: ColoredBox(
      color: StrumentoTokens.of(context).ink.withValues(alpha: 0.1),
      child: const SizedBox(height: 1, width: double.infinity),
    ),
  );
}

/// "Rata — Non è una rata >": the row that opens the plans.
class _RataRow extends StatelessWidget {
  const _RataRow({
    super.key,
    required this.label,
    required this.value,
    required this.onPressed,
  });

  final String label;
  final String value;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return Semantics(
      button: true,
      label: '$label, $value',
      onTap: onPressed,
      excludeSemantics: true,
      child: Pressable(
        onPressed: onPressed,
        pressedScale: 0.99,
        builder: (context, pressed) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Text(
                label,
                style: StrumentoText.value.copyWith(
                  color: t.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: StrumentoText.detail.copyWith(color: t.soft),
                ),
              ),
              Icon(Icons.chevron_right, color: t.soft),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReimbursementRow extends StatelessWidget {
  const _ReimbursementRow({
    required this.income,
    required this.subtitle,
    required this.amount,
    required this.unlinkLabel,
    required this.onUnlink,
  });

  final Transaction income;
  final String subtitle;
  final String amount;
  final String unlinkLabel;
  final VoidCallback onUnlink;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: t.ink.withValues(alpha: 0.1))),
      ),
      child: SizedBox(
        height: 64,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reimburseTitle(income),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: StrumentoText.value.copyWith(
                      color: t.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: StrumentoText.label.copyWith(color: t.soft),
                  ),
                ],
              ),
            ),
            Text(
              amount,
              style: StrumentoText.value.copyWith(
                color: t.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 6),
            RoundKey(
              key: TransactionPage.unlinkKey(income.id),
              icon: Icons.link_off,
              label: unlinkLabel,
              size: 40,
              onPressed: onUnlink,
            ),
          ],
        ),
      ),
    );
  }
}

/// One end of a giroconto: the account, big, with its balance at the foot; the
/// destination is set right-aligned so the swap key between them reads as a hinge.
class _EndTile extends StatelessWidget {
  const _EndTile({
    super.key,
    required this.label,
    required this.value,
    required this.balance,
    required this.alignEnd,
    required this.chosen,
    required this.onPressed,
  });

  final String label;
  final String value;
  final String? balance;
  final bool alignEnd;
  final bool chosen;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final align = alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    return Semantics(
      button: true,
      label: '$label, $value${balance == null ? '' : ', $balance'}',
      onTap: onPressed,
      excludeSemantics: true,
      child: Pressable(
        onPressed: onPressed,
        pressedScale: 0.98,
        builder: (context, pressed) => DecoratedBox(
          key: InstrumentTile.faceKey,
          decoration: BoxDecoration(
            color: t.tile,
            borderRadius: BorderRadius.circular(22),
            border: chosen ? Border.all(color: t.ink, width: 2) : null,
          ),
          child: SizedBox(
            height: _TransactionPageState._tileHeight + 22,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 11),
              child: Column(
                crossAxisAlignment: align,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    label,
                    style: StrumentoText.label.copyWith(color: t.soft),
                  ),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: StrumentoText.name.copyWith(
                      color: t.ink,
                      fontSize: 20,
                    ),
                  ),
                  Text(
                    balance ?? '',
                    maxLines: 1,
                    style: StrumentoText.label.copyWith(color: t.soft),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The tile of a reimbursement seen from the income: the expense it pays back,
/// how much of it has come back and a bar. Tapping it opens the expense.
class _RepaidTile extends StatelessWidget {
  const _RepaidTile({
    super.key,
    required this.label,
    required this.value,
    required this.line,
    required this.progress,
    required this.onPressed,
    required this.onChange,
    required this.changeLabel,
  });

  final String label;
  final String value;
  final String? line;
  final double progress;
  final VoidCallback? onPressed;

  /// The link disc is a key too: it opens the choice of the expense, whose
  /// first row takes the link off.
  final VoidCallback onChange;
  final String changeLabel;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final tile = Semantics(
      button: onPressed != null,
      label: '$label, $value${line == null ? '' : ', $line'}',
      onTap: onPressed,
      excludeSemantics: true,
      child: Pressable(
        onPressed: onPressed,
        pressedScale: 0.98,
        builder: (context, pressed) => DecoratedBox(
          key: InstrumentTile.faceKey,
          decoration: BoxDecoration(
            color: t.tile,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The link key stands over the tile's corner.
                SizedBox(
                  height: 36,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Text(
                      label,
                      style: StrumentoText.label.copyWith(color: t.soft),
                    ),
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: StrumentoText.name.copyWith(
                    color: t.ink,
                    fontSize: 20,
                  ),
                ),
                if (line != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    line!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: StrumentoText.label.copyWith(color: t.soft),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      color: t.ink,
                      backgroundColor: t.ink.withValues(alpha: 0.12),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    return Stack(
      children: [
        tile,
        Positioned(
          top: 4,
          right: 6,
          child: RoundKey(
            key: TransactionPage.changeLinkKey,
            icon: Icons.link,
            label: changeLabel,
            size: 34,
            onPressed: onChange,
          ),
        ),
      ],
    );
  }
}
