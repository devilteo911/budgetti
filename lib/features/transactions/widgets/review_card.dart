import 'package:budgetti/core/add_rules.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/review_rules.dart';
import 'package:budgetti/core/services/pending_transaction_service.dart'
    show Approval, ApprovalStatus, draftForeignAmount, draftPrefill;
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/app_sheet.dart' show sheetBottomPadding;
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/dials.dart';
import 'package:budgetti/core/widgets/instrument/keypad.dart';
import 'package:budgetti/core/widgets/instrument/tile.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/core/database/database.dart' show PendingTransaction;
import 'package:budgetti/features/transactions/add_transaction_screen.dart';
import 'package:budgetti/features/transactions/widgets/add_panels.dart';
import 'package:budgetti/features/transactions/widgets/add_parts.dart'
    show IconDisc;
import 'package:budgetti/features/transactions/widgets/review_parts.dart';
import 'package:budgetti/models/account.dart';
import 'package:budgetti/models/category.dart';
import 'package:budgetti/models/tag.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// What the owner corrected on the card, handed to the booking: nothing set is
/// the draft as captured.
typedef ApproveArgs = ({
  String? type,
  String? accountId,
  String? toAccountId,
  DateTime? date,
  double othersShare,
  double? euroAmount,
  List<String> tags,
});

/// A toast keeps 14 clear of the buttons (a button is 56 high, over the gesture
/// bar's room: [sheetBottomPadding]), so Ignore and Approve are the next touch.
/// A floating snackbar is already lifted by the system inset: only the rest counts.
double reviewFootClearance(BuildContext context) =>
    sheetBottomPadding(context) - MediaQuery.viewPaddingOf(context).bottom + 70;

/// The keys of the review inbox, for tests and the screen that owns them.
class ReviewKeys {
  ReviewKeys._();

  static const approve = Key('review-approve');
  static const ignore = Key('review-ignore');
  static const card = Key('review-card');
  static const toggle = Key('review-toggle');
  static const pager = Key('review-pager');
  static const category = Key('review-category');
  static const account = Key('review-account');
  static const date = Key('review-date');
  static const split = Key('review-split');
  static const tags = Key('review-tags');
  static const different = Key('review-different');
  static const same = Key('review-same');
  static const kindExpense = Key('review-kind-expense');
  static const kindTransfer = Key('review-kind-transfer');
  static const copy = Key('review-copy');
  static const fill = Key('review-fill');
  static const approveReady = Key('review-approve-ready');
  static const listFoot = Key('review-list-foot');
  static const backHome = Key('review-back-home');
  static Key differs(String field) => ValueKey('review-differs-$field');
  static Key destination(String id) => ValueKey('review-destination-$id');
  static Key row(String id) => ValueKey('review-row-$id');
  static Key rowApprove(String id) => ValueKey('review-row-approve-$id');
  static Key source(String label) => ValueKey('review-source-$label');
}

enum _Panel { category, account, date, split, tags }

/// The word for a draft's source on the card.
String sourceName(String source) => switch (source) {
  'revolut' => 'Revolut',
  'paypal' => 'PayPal',
  'widiba' => 'Widiba',
  _ => source,
};

/// One draft, as the Da rivedere board draws it: the display, then what it asks
/// of the owner (four tiles to correct it, a table against what is already in the
/// account, two big choices, the euro keypad, the text that could not be read), and
/// at the foot the buttons. Where it stands in the queue ("1 di 3") is on the
/// display, where the lamp is. Booking is the screen's ([onBook]): the card only
/// gathers what the owner corrected.
class ReviewCard extends ConsumerStatefulWidget {
  const ReviewCard({
    super.key,
    required this.draft,
    required this.position,
    required this.total,
    required this.now,
    required this.onBook,
    required this.onIgnore,
    this.openAccount = false,
  });

  final PendingTransaction draft;
  final int position;
  final int total;
  final DateTime now;
  final Future<Approval> Function(ApproveArgs args) onBook;
  final VoidCallback onIgnore;

  /// Opens on the account panel: the list tried to book a draft that matches no
  /// account.
  final bool openAccount;

  @override
  ConsumerState<ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends ConsumerState<ReviewCard> {
  _Panel? _panel;
  String? _kind;
  String? _toAccountId;
  String? _accountId;
  String? _resolvedId;
  DateTime? _date;
  int _people = 1;
  int _offered = 0;
  bool _all = false;
  bool _splitTouched = false;
  String _typed = '';
  double? _estimate;
  bool _needAmount = false;
  bool _busy = false;
  final _tags = <String>{};

  PendingTransaction get _d => widget.draft;
  DraftNeed get _need => draftNeed(_d);

  @override
  void initState() {
    super.initState();
    if (widget.openAccount) _panel = _Panel.account;
    ref
        .read(pendingTransactionServiceProvider)
        .resolveAccountIdForSource(_d.source)
        .then((id) {
          if (mounted) setState(() => _resolvedId = id);
        });
    final foreign = draftForeignAmount(_d);
    if (foreign != null) {
      ref
          .read(euroEstimatorProvider)(_d.parsedAmount.abs(), foreign.currency)
          .then((euros) {
            if (!mounted || euros == null) return;
            setState(() {
              _estimate = euros;
              if (_typed.isEmpty) _typed = amountEntryText(euros);
            });
          });
    }
  }

  String? get _fromAccountId => _accountId ?? _resolvedId;

  void _close() => _panel = null;

  void _open(_Panel p) => setState(() => _panel = _panel == p ? null : p);

  void _toggleTag(String name) => setState(() {
    if (!_tags.remove(name)) _tags.add(name);
  });

  double get _share => _splitTouched
      ? othersShareOf(
          _d.parsedAmount.abs(),
          _people,
          offered: _offered,
          all: _all,
        )
      : 0;

  /// The tags chosen, in the order of the owner's list; one deleted or renamed
  /// meanwhile is not written.
  List<String> get _chosenTags => [
    for (final tag in ref.read(tagsProvider).value ?? const <Tag>[])
      if (_tags.contains(tag.name)) tag.name,
  ];

  bool get _canApprove => switch (_need) {
    DraftNeed.none => true,
    DraftNeed.kind =>
      _kind == 'expense' || (_kind == 'transfer' && _toAccountId != null),
    _ => false,
  };

  Future<void> _approve() async {
    if (_busy || !_canApprove) return;
    setState(() => _busy = true);
    try {
      final a = await widget.onBook((
        type: _kind,
        accountId: _accountId,
        toAccountId: _kind == 'transfer' ? _toAccountId : null,
        date: _date,
        othersShare: _share,
        euroAmount: null,
        tags: _chosenTags,
      ));
      if (mounted && a.status == ApprovalStatus.needsWallet) {
        setState(() => _panel = _Panel.account);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveForeign() async {
    if (_busy) return;
    final euros = amountOf(_typed);
    if (euros <= 0) {
      setState(() => _needAmount = true);
      return;
    }
    setState(() => _busy = true);
    try {
      final a = await widget.onBook((
        type: null,
        accountId: _accountId,
        toAccountId: null,
        date: _date,
        othersShare: 0,
        euroAmount: euros,
        tags: _chosenTags,
      ));
      if (mounted && a.status == ApprovalStatus.needsWallet) {
        setState(() => _panel = _Panel.account);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Ignore waits for a booking in flight: the two would race for the draft.
  void _ignore() {
    if (!_busy) widget.onIgnore();
  }

  void _key(String key) => setState(() {
    _needAmount = false;
    _typed = pressAmountKey(_typed, key);
  });

  Future<void> _fillByHand() async {
    final service = ref.read(pendingTransactionServiceProvider);
    // Read before the add screen opens: the draft leaves the queue when it is
    // saved, and this card may be gone by then.
    final tally = ref.read(reviewTallyProvider.notifier);
    final id =
        _resolvedId ?? await service.resolveAccountIdForSource(_d.source);
    if (!mounted) return;
    await openAddTransaction(
      context,
      prefill: draftPrefill(_d, accountId: id),
      onSave: (tx) async {
        // False = handled meanwhile: fail loudly rather than pretend it booked.
        if (!await service.approveWith(_d.id, tx)) {
          throw StateError('draft ${_d.id} was already handled');
        }
        tally.add(booked: 1);
      },
    );
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        instrumentToast(
          context,
          context.l10n.revCopied,
          clearance: reviewFootClearance(context),
        ),
      );
  }

  String _name(List<Account> accounts, String? id) =>
      accounts.where((a) => a.id == id).firstOrNull?.name ?? '—';

  String _when(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final at = _d.emailReceivedAt;
    final source = sourceName(_d.source);
    return DateUtils.isSameDay(at, widget.now)
        ? l10n.revFromToday(source, DateFormat.Hm(locale).format(at))
        : l10n.revFromDay(source, DateFormat('d MMMM', locale).format(at));
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final currency = ref.watch(currencyProvider);
    final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
    final need = _need;
    final decimal = NumberFormat.decimalPattern(locale).symbols.DECIMAL_SEP;
    final signed = _d.parsedAmount < 0 ? '−' : '+';
    final foreign = draftForeignAmount(_d);
    final quote = rawQuote(_d);
    final tags = ref.watch(tagsProvider).value ?? const <Tag>[];
    // Like the category's: the tile says what is chosen and opens the choice.
    final tagTile = tags.isEmpty
        ? null
        : InstrumentTile(
            key: ReviewKeys.tags,
            label: l10n.commonTags,
            value: _chosenTags.isEmpty
                ? l10n.commonNone
                : _chosenTags.join(', '),
            height: _tileHeight,
            adornment: const IconDisc(icon: Icons.sell_outlined),
            onPressed: () => _open(_Panel.tags),
          );

    final hairline = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(height: 1, thickness: 1, color: t.soft.withValues(alpha: 0.2)),
        const SizedBox(height: 10),
      ],
    );
    Widget? footer(String? text, {int? maxLines}) => text == null
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              hairline,
              Text(
                text,
                maxLines: maxLines,
                overflow: maxLines == null ? null : TextOverflow.ellipsis,
                style: StrumentoText.label.copyWith(color: t.soft),
              ),
            ],
          );

    final counter = l10n.revPosition(widget.position, widget.total);
    final big = StrumentoText.figureHero;
    final display = switch (need) {
      DraftNeed.unreadable => InstrumentDisplay(
        label: _when(context),
        counter: counter,
        lamp: true,
        figure: l10n.revUnreadFigure,
        title: _d.source == 'widiba'
            ? l10n.revUnreadEmail
            : l10n.revUnreadNotification,
        footer: footer(l10n.revUnreadCaption),
      ),
      DraftNeed.foreign => InstrumentDisplay(
        label: _when(context),
        counter: counter,
        lamp: true,
        editing: true,
        figure: _typed.isEmpty ? null : _typed.replaceAll('.', decimal),
        unit: currency.currencySymbol,
        title: draftTitle(_d),
        figureStyle: big,
        footer: footer(
          _needAmount
              ? l10n.revForeignNeedAmount
              : _estimate == null
              ? l10n.revForeignNoRate('${foreign!.amount} ${foreign.currency}')
              : l10n.revForeignCaption(
                  '${foreign!.amount} ${foreign.currency}',
                ),
        ),
      ),
      DraftNeed.duplicate => InstrumentDisplay(
        label: _when(context),
        counter: counter,
        lamp: true,
        figure: '$signed${plainMoney(currency, _d.parsedAmount.abs())}',
        unit: currency.currencySymbol,
        title: draftTitle(_d),
        figureStyle: big,
        footer: footer(l10n.revDuplicateCaption),
      ),
      DraftNeed.kind => InstrumentDisplay(
        label: _when(context),
        counter: counter,
        lamp: true,
        figure: '$signed${plainMoney(currency, _d.parsedAmount.abs())}',
        unit: currency.currencySymbol,
        title: draftTitle(_d),
        figureStyle: big,
        footer: footer(l10n.revKindCaption),
      ),
      DraftNeed.none => InstrumentDisplay(
        label: _when(context),
        counter: counter,
        figure: '$signed${plainMoney(currency, _d.parsedAmount.abs())}',
        unit: currency.currencySymbol,
        title: draftTitle(_d),
        figureStyle: big,
        // A long push is cut at two lines: the display stays the figure's.
        footer: footer(quote == null ? null : '«$quote»', maxLines: 2),
      ),
    };

    // Only the buttons decide: a finger across the display turns to another
    // draft (the inbox's pager) and books nothing.
    final card = KeyedSubtree(key: ReviewKeys.card, child: display);

    Widget middle;
    Widget actions;
    switch (need) {
      case DraftNeed.none:
        middle = _tiles(context, accounts, currency, locale, tags, tagTile);
        actions = _buttons(
          context,
          primary: l10n.txApprove,
          onPrimary: _approve,
        );
      case DraftNeed.duplicate:
        middle = _compare(context, accounts, currency, locale);
        actions = Row(
          children: [
            Expanded(
              flex: 4,
              child: BarButton(
                key: ReviewKeys.different,
                label: l10n.txNoDifferent,
                tone: BarButtonTone.secondary,
                wide: true,
                onPressed: () => ref
                    .read(pendingTransactionServiceProvider)
                    .clearDuplicateFlag(_d.id),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 5,
              child: BarButton(
                key: ReviewKeys.same,
                label: l10n.txYesSame,
                wide: true,
                onPressed: _ignore,
              ),
            ),
          ],
        );
      case DraftNeed.kind:
        // A draft that matches no account asks for one in place of the choices.
        middle = switch (_panel) {
          _Panel.account => _accountPanel(accounts, currency),
          _Panel.tags => _tagPanel(tags),
          _ => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _choices(context, accounts),
              if (tagTile != null) ...[const SizedBox(height: 10), tagTile],
            ],
          ),
        };
        actions = _buttons(
          context,
          primary: _kind == 'transfer'
              ? l10n.revApproveTransfer
              : l10n.txApprove,
          onPrimary: _canApprove ? _approve : null,
        );
      case DraftNeed.foreign:
        middle = switch (_panel) {
          _Panel.account => _accountPanel(accounts, currency),
          _Panel.tags => _tagPanel(tags),
          _ => tagTile ?? const SizedBox.shrink(),
        };
        actions = const SizedBox.shrink();
      case DraftNeed.unreadable:
        middle = _rawText(context);
        actions = _buttons(
          context,
          primary: l10n.revFillByHand,
          onPrimary: _fillByHand,
          primaryKey: ReviewKeys.fill,
        );
    }

    // The display and the foot stay where they are; what lies between them
    // scrolls if the phone is too short for a panel (no intrinsic sizes: the
    // keypad measures itself).
    return PopScope(
      canPop: _panel == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(_close);
      },
      // The inbox turns the card with a finger across it. A dial is turned with a
      // finger too, and reads raw pointers, so it cannot win the drag against the
      // pager: while one is open this claims the horizontal drag and drops it, as
      // Dettaglio's pager is locked (a swipe would throw the correction away).
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: _panel == _Panel.date || _panel == _Panel.split
            ? (_) {}
            : null,
        child: Padding(
          padding: EdgeInsets.fromLTRB(14, 0, 14, sheetBottomPadding(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              card,
              const SizedBox(height: 12),
              Expanded(
                child: need == DraftNeed.unreadable
                    ? middle
                    : SingleChildScrollView(child: middle),
              ),
              const SizedBox(height: 12),
              if (need == DraftNeed.foreign && _panel == null)
                Keypad(
                  decimal: decimal,
                  onKey: _key,
                  onScan: _ignore,
                  scanText: l10n.txIgnore,
                  onSave: _busy ? null : _saveForeign,
                  saveLabel: l10n.txApprove,
                  scanLabel: l10n.txIgnore,
                  backLabel: l10n.addBackspace,
                )
              else
                actions,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buttons(
    BuildContext context, {
    required String primary,
    required VoidCallback? onPrimary,
    Key primaryKey = ReviewKeys.approve,
  }) => Row(
    children: [
      Expanded(
        flex: 4,
        child: BarButton(
          key: ReviewKeys.ignore,
          label: context.l10n.txIgnore,
          tone: BarButtonTone.secondary,
          wide: true,
          onPressed: _ignore,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        flex: 7,
        child: BarButton(
          key: primaryKey,
          label: primary,
          wide: true,
          busy: _busy,
          onPressed: onPrimary,
        ),
      ),
    ],
  );

  static const double _tileHeight = 100;

  Widget _row(Widget a, Widget b) => Row(
    children: [
      Expanded(child: a),
      const SizedBox(width: 10),
      Expanded(child: b),
    ],
  );

  Widget _tiles(
    BuildContext context,
    List<Account> accounts,
    NumberFormat currency,
    String locale,
    List<Tag> tags,
    Widget? tagTile,
  ) {
    final l10n = context.l10n;
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final icons = ref.watch(categoryIconCacheProvider);
    final service = ref.read(pendingTransactionServiceProvider);
    final income = _d.suggestedType == 'income';
    final suggested = _d.suggestedCategory;

    final panel = switch (_panel) {
      null => null,
      _Panel.category => CategoryPanel(
        categories: [
          for (final Category c in categories)
            if (c.type == (income ? 'income' : 'expense')) c,
        ],
        icons: icons,
        selected: suggested,
        onPicked: (c) {
          setState(_close);
          service.setSuggestedCategory(_d.id, c.name);
        },
      ),
      _Panel.account => _accountPanel(accounts, currency),
      _Panel.date => DatePanel(
        date: _date ?? _d.parsedDate,
        now: widget.now,
        first: DateTime(2020),
        locale: locale,
        onChanged: (d) => setState(() => _date = d),
        onDone: () => setState(_close),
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
        onDone: () => setState(_close),
      ),
      _Panel.tags => _tagPanel(tags),
    };
    if (panel != null) return panel;

    final split = _splitTouched && (_all || _people > 1);
    final categoryTile = InstrumentTile(
      key: ReviewKeys.category,
      label: suggested == null
          ? l10n.commonCategory
          : l10n.revCategorySuggested,
      value: suggested ?? l10n.revNoCategory,
      height: _tileHeight,
      adornment: IconDisc(icon: icons[suggested] ?? Icons.category_outlined),
      onPressed: () => _open(_Panel.category),
    );
    final accountTile = InstrumentTile(
      key: ReviewKeys.account,
      label: l10n.commonWallet,
      value: _name(accounts, _fromAccountId),
      height: _tileHeight,
      adornment: const IconDisc(icon: Icons.credit_card_outlined),
      onPressed: () => _open(_Panel.account),
    );
    final shownDate = _date ?? _d.parsedDate;
    final dateTile = InstrumentTile(
      key: ReviewKeys.date,
      label: l10n.commonDate,
      value: tileDate(
        shownDate,
        widget.now,
        today: l10n.movToday,
        yesterday: l10n.movYesterday,
        locale: locale,
      ),
      height: _tileHeight,
      adornment: const TickGlyph(),
      onPressed: () => _open(_Panel.date),
    );
    final splitTile = InstrumentTile(
      key: ReviewKeys.split,
      label: l10n.addSplit,
      value: !split
          ? l10n.addSplitNo
          : _all
          ? l10n.addSplitAll
          : _offered > 0
          ? l10n.detSplitOffer(_people, _offered)
          : l10n.addSplitIn(_people),
      height: _tileHeight,
      adornment: KnobGlyph(count: split ? _people : 1, lit: split),
      onPressed: () => _open(_Panel.split),
    );
    return Column(
      children: [
        _row(categoryTile, accountTile),
        const SizedBox(height: 10),
        // A reimbursement or a credit has no share to split: the tags take the
        // free place.
        if (!income)
          _row(dateTile, splitTile)
        else if (tagTile == null)
          dateTile
        else
          _row(dateTile, tagTile),
        if (!income && tagTile != null) ...[
          const SizedBox(height: 10),
          tagTile,
        ],
      ],
    );
  }

  Widget _tagPanel(List<Tag> tags) => TagPanel(
    tags: [for (final tag in tags) tag.name],
    selected: _tags,
    onToggle: _toggleTag,
    onDone: () => setState(_close),
  );

  Widget _accountPanel(List<Account> accounts, NumberFormat currency) =>
      AccountPanel(
        accounts: accounts,
        selectedId: _fromAccountId,
        currency: currency,
        onPicked: (a) => setState(() {
          _accountId = a.id;
          _close();
        }),
      );

  Widget _compare(
    BuildContext context,
    List<Account> accounts,
    NumberFormat currency,
    String locale,
  ) {
    final l10n = context.l10n;
    final t = StrumentoTokens.of(context);
    final tx = ref
        .watch(duplicateSourceTxProvider(_d.duplicateOfId!))
        .maybeWhen(data: (tx) => tx, orElse: () => null);
    if (tx == null) return const SizedBox.shrink();

    String day(DateTime d) => DateFormat(
      d.year == widget.now.year ? 'd MMM' : 'd MMM y',
      locale,
    ).format(d);
    String? nameOf(String? id) =>
        accounts.where((a) => a.id == id).firstOrNull?.name;
    // A transfer twin (the owner's own Widiba -> Revolut move) belongs to two
    // accounts: name both, and it is unsigned (its leg is a credit here).
    final transfer = tx.type == 'transfer';
    final to = transfer ? nameOf(tx.toAccountId) : null;
    final from = nameOf(tx.accountId);
    final twinAccount = from != null && to != null
        ? '$from → $to'
        : from ?? '—';
    // The draft of a credit sits in the transfer's destination: that is its account.
    final twinAccountId = transfer && tx.toAccountId == _fromAccountId
        ? tx.toAccountId
        : tx.accountId;
    final flags = compareRows(
      draftName: draftTitle(_d),
      draftDate: _d.parsedDate,
      draftAmount: _d.parsedAmount,
      draftAccountId: _fromAccountId,
      twinName: tx.description,
      twinDate: tx.date,
      twinAmount: tx.amount,
      twinAccountId: twinAccountId,
    );
    bool differs(CompareField f) =>
        flags.singleWhere((r) => r.field == f).differs;
    String signed(double v, {required bool unsigned}) {
      final s = plainMoney(currency, v.abs());
      return unsigned ? s : '${v < 0 ? '−' : '+'}$s';
    }

    final rows = [
      (
        field: CompareField.name,
        label: l10n.revFieldName,
        draft: draftTitle(_d),
        twin: tx.description,
        differs: differs(CompareField.name),
      ),
      (
        field: CompareField.date,
        label: l10n.commonDate,
        draft: day(_d.parsedDate),
        twin: day(tx.date),
        differs: differs(CompareField.date),
      ),
      (
        field: CompareField.amount,
        label: l10n.revFieldAmount,
        draft: draftAmountText(currency),
        twin: signed(tx.amount, unsigned: transfer),
        differs: differs(CompareField.amount),
      ),
      (
        field: CompareField.account,
        label: l10n.commonWallet,
        draft: _name(accounts, _fromAccountId),
        twin: twinAccount,
        differs: differs(CompareField.account),
      ),
    ];
    return Column(
      children: [
        CompareTable(
          fromMessage: l10n.txFromEmail,
          inAccount: l10n.txAlreadyInAccount,
          rows: rows,
          differsKey: (f) => ReviewKeys.differs(f.name),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            l10n.revSameNote,
            style: StrumentoText.label.copyWith(color: t.soft),
          ),
        ),
      ],
    );
  }

  String draftAmountText(NumberFormat currency) {
    final foreign = draftForeignAmount(_d);
    if (foreign != null) {
      return '${_d.parsedAmount < 0 ? '−' : '+'}${foreign.amount} ${foreign.currency}';
    }
    return '${_d.parsedAmount < 0 ? '−' : '+'}'
        '${plainMoney(currency, _d.parsedAmount.abs())}';
  }

  Widget _choices(BuildContext context, List<Account> accounts) {
    final l10n = context.l10n;
    final t = StrumentoTokens.of(context);
    final others = [
      for (final a in accounts)
        if (a.id != _fromAccountId) a,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _row(
          ChoiceTile(
            key: ReviewKeys.kindExpense,
            icon: Icons.north_east,
            title: l10n.revAnExpense,
            subtitle: l10n.revMoneyOut,
            chosen: _kind == 'expense',
            onPressed: () => setState(() {
              _kind = 'expense';
              _toAccountId = null;
            }),
          ),
          ChoiceTile(
            key: ReviewKeys.kindTransfer,
            icon: Icons.swap_horiz,
            title: l10n.revATransfer,
            subtitle: l10n.revBetweenYours,
            chosen: _kind == 'transfer',
            onPressed: () => setState(() => _kind = 'transfer'),
          ),
        ),
        if (_kind == 'transfer') ...[
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 8),
            child: Text(
              l10n.revToWhich,
              style: StrumentoText.label.copyWith(color: t.soft),
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in others)
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 96),
                  child: AccountChip(
                    key: ReviewKeys.destination(a.id),
                    label: a.name,
                    chosen: _toAccountId == a.id,
                    onPressed: () => setState(() => _toAccountId = a.id),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _rawText(BuildContext context) {
    final l10n = context.l10n;
    final t = StrumentoTokens.of(context);
    final text = _d.rawSnippet.isEmpty
        ? l10n.txNoContent
        : _d.rawSnippet.replaceAll(' ⟂ ', ' · ');
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.tile,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.revRawText,
                    style: StrumentoText.label.copyWith(color: t.soft),
                  ),
                ),
                TextButton(
                  key: ReviewKeys.copy,
                  onPressed: () => _copy(text),
                  child: Text(
                    l10n.revCopy,
                    style: StrumentoText.control.copyWith(
                      fontWeight: FontWeight.w600,
                      color: t.ink,
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.only(right: 10),
                  // Selectable: this text is what the parser gets taught from.
                  child: SelectableText(
                    text,
                    style: StrumentoText.text.copyWith(color: t.ink),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
