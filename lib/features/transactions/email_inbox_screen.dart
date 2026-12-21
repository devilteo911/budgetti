import 'dart:math' as math;

import 'package:budgetti/core/database/database.dart' show PendingTransaction;
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/review_rules.dart';
import 'package:budgetti/core/services/pending_transaction_service.dart'
    show Approval, ApprovalStatus, draftForeignAmount;
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/app_sheet.dart' show sheetBottomPadding;
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/error_state.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/round_key.dart';
import 'package:budgetti/core/widgets/instrument/segments.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/features/transactions/widgets/review_card.dart';
import 'package:budgetti/features/transactions/widgets/review_parts.dart';
import 'package:budgetti/models/transaction.dart' as model;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Da rivedere: the drafts captured from the bank (Widiba e-mails, Revolut and
/// PayPal pushes) and the messages the parser could not read, waiting for the
/// owner. One draft at a time on a card, or all of them in a list; approving
/// books a transaction on the account of the draft's source, ignoring drops it,
/// and for a few seconds after either, "Annulla" takes it back.
class EmailInboxScreen extends ConsumerStatefulWidget {
  const EmailInboxScreen({super.key, this.now});

  /// The clock, for tests.
  final DateTime? now;

  @override
  ConsumerState<EmailInboxScreen> createState() => _EmailInboxScreenState();
}

/// The draft's amount in ITS currency. A euro draft goes through [currency]; a
/// foreign push keeps its original figure ("12,50 $", unsigned, as the board has
/// it), because the stored amount is that figure read as euros and showing it as
/// euros would be a lie.
String draftAmountLabel(PendingTransaction d, NumberFormat currency) {
  final foreign = draftForeignAmount(d);
  if (foreign == null) return currency.format(d.parsedAmount);
  // ponytail: the two currencies the parser reads besides the euro; any other
  // code is shown as it came.
  final sign = const {'USD': r'$', 'GBP': '£'}[foreign.currency];
  return '${foreign.amount} ${sign ?? foreign.currency}';
}

class _EmailInboxScreenState extends ConsumerState<EmailInboxScreen> {
  bool _list = false;
  String? _currentId;
  int _lastIndex = 0;
  String? _openAccountFor;

  DateTime get _now => widget.now ?? DateTime.now();

  ScaffoldMessengerState? _messenger;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _messenger = ScaffoldMessenger.maybeOf(context);
  }

  @override
  void dispose() {
    // The messenger is the app's: a toast left on it would roll over to the next
    // screen and stay there, its Annulla pointing at nothing. After the frame,
    // because a screen leaving cannot ask its ancestor to rebuild.
    final messenger = _messenger;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (messenger != null && messenger.mounted) messenger.clearSnackBars();
    });
    super.dispose();
  }

  /// Brings the draft back to the card after an Undo.
  void _show(String id) => setState(() {
    _list = false;
    _currentId = id;
    _openAccountFor = null;
  });

  /// Opens the card of [id] (a row of the list, a tick, a draft the list could not
  /// book on its own).
  void _openCard(String id, {bool account = false}) => setState(() {
    _list = false;
    _currentId = id;
    _openAccountFor = account ? id : null;
  });

  void _say(String message, {VoidCallback? undo}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        instrumentToast(
          context,
          message,
          undo: undo,
          clearance: reviewFootClearance(context),
        ),
      );
  }

  String _nameOf(PendingTransaction d) => _draftName(context, d);

  /// Asks the service until it books or says what it still needs: every rule is
  /// the service's, the screen owns the questions and the words. A missing
  /// question (a kind, an account, an amount in euros) is the card's to ask, so
  /// the caller gets the answer back.
  Future<Approval> _book(PendingTransaction d, ApproveArgs args) async {
    final service = ref.read(pendingTransactionServiceProvider);
    final a = await service.tryApprove(
      d,
      type: args.type,
      accountId: args.accountId,
      toAccountId: args.toAccountId,
      date: args.date,
      othersShare: args.othersShare,
      euroAmount: args.euroAmount,
      tags: args.tags,
    );
    if (!mounted) return a;
    switch (a.status) {
      case ApprovalStatus.booked:
        ref.read(reviewTallyProvider.notifier).add(booked: 1);
        final tx = a.transaction!;
        _say(
          context.l10n.revBooked(_nameOf(d)),
          // A transfer may have taken an income over: it has no way back.
          undo: tx.type == 'transfer' ? null : () => _undoBook(d, tx),
        );
      case ApprovalStatus.movesNothing:
        _say(context.l10n.txPleaseSelectOtherWallet);
      case ApprovalStatus.duplicate:
      case ApprovalStatus.alreadyHandled:
        // The card re-renders with the table (or goes away) via the stream.
        _say(context.l10n.txNowLooksDuplicate);
      case ApprovalStatus.needsEuroAmount:
      case ApprovalStatus.needsKind:
      case ApprovalStatus.needsDestination:
      case ApprovalStatus.needsWallet:
        break;
    }
    return a;
  }

  Future<void> _undoBook(PendingTransaction d, model.Transaction tx) async {
    final ok = await ref
        .read(pendingTransactionServiceProvider)
        .undoApproval(d.id, tx);
    if (!ok || !mounted) return;
    ref.read(reviewTallyProvider.notifier).add(booked: -1);
    _show(d.id);
  }

  Future<void> _ignore(PendingTransaction d) async {
    await ref.read(pendingTransactionServiceProvider).reject(d.id);
    if (!mounted) return;
    ref.read(reviewTallyProvider.notifier).add(ignored: 1);
    _say(
      context.l10n.revIgnored(_nameOf(d)),
      undo: () async {
        await ref
            .read(pendingTransactionServiceProvider)
            .restore(d.id, d.status == 'skipped' ? 'skipped' : 'pending');
        if (!mounted) return;
        ref.read(reviewTallyProvider.notifier).add(ignored: -1);
        _show(d.id);
      },
    );
  }

  /// A key of the list: books the draft as captured. What it cannot answer on its
  /// own (no account matches, a question) is taken to the card.
  Future<void> _bookQuick(PendingTransaction d) async {
    final a = await _book(d, _plain);
    if (!mounted) return;
    switch (a.status) {
      case ApprovalStatus.needsWallet:
        _openCard(d.id, account: true);
      case ApprovalStatus.needsEuroAmount:
      case ApprovalStatus.needsKind:
      case ApprovalStatus.needsDestination:
        _openCard(d.id);
      default:
        break;
    }
  }

  static const ApproveArgs _plain = (
    type: null,
    accountId: null,
    toAccountId: null,
    date: null,
    othersShare: 0,
    euroAmount: null,
    tags: <String>[],
  );

  Future<void> _approveReady(List<PendingTransaction> ready) async {
    final service = ref.read(pendingTransactionServiceProvider);
    final done = <(PendingTransaction, model.Transaction)>[];
    for (final d in ready) {
      final a = await service.tryApprove(d);
      if (a.status == ApprovalStatus.booked) done.add((d, a.transaction!));
    }
    if (!mounted || done.isEmpty) return;
    ref.read(reviewTallyProvider.notifier).add(booked: done.length);
    _say(
      context.l10n.revBookedMany(done.length),
      undo: () async {
        var back = 0;
        for (final (d, tx) in done) {
          if (await service.undoApproval(d.id, tx)) back++;
        }
        if (!mounted) return;
        ref.read(reviewTallyProvider.notifier).add(booked: -back);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final pending = ref.watch(pendingTransactionsProvider);
    final skipped = ref.watch(skippedEmailsProvider);
    final loading = pending.isLoading || skipped.isLoading;
    final error = pending.error ?? skipped.error;
    final queue = <PendingTransaction>[...?pending.value, ...?skipped.value];

    // The draft on the card stays put while others come and go; once it is
    // decided, the one that took its place is the next.
    var current = queue.indexWhere((d) => d.id == _currentId);
    if (current < 0 && queue.isNotEmpty) {
      current = math.min(_lastIndex, queue.length - 1);
      _currentId = queue[current].id;
      _openAccountFor = null;
    }
    if (current >= 0) _lastIndex = current;

    final Widget body;
    if (error != null && queue.isEmpty) {
      body = ErrorState(
        error: error,
        onRetry: () {
          ref.invalidate(pendingTransactionsProvider);
          ref.invalidate(skippedEmailsProvider);
        },
      );
    } else if (loading && queue.isEmpty) {
      body = const SizedBox.shrink();
    } else if (queue.isEmpty) {
      body = _AllClear(now: _now);
    } else if (_list) {
      body = _DraftList(
        queue: queue,
        now: _now,
        onOpen: _openCard,
        onApprove: _bookQuick,
        onApproveReady: _approveReady,
      );
    } else {
      body = _CardPager(
        key: ReviewKeys.pager,
        count: queue.length,
        index: current,
        // A finger moved the card: it is the one on the card now, so a draft that
        // arrives ahead of it does not take its place.
        onPage: (i) {
          _currentId = queue[i].id;
          _lastIndex = i;
          _openAccountFor = null;
        },
        itemBuilder: (context, i) {
          final d = queue[i];
          return ReviewCard(
            key: ValueKey(d.id),
            draft: d,
            position: i + 1,
            total: queue.length,
            now: _now,
            openAccount: _openAccountFor == d.id,
            onBook: (args) => _book(d, args),
            onIgnore: () => _ignore(d),
          );
        },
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
                title: l10n.txReviewInbox,
                trailing: queue.isEmpty
                    ? null
                    : RoundKey(
                        key: ReviewKeys.toggle,
                        icon: _list
                            ? Icons.crop_portrait_outlined
                            : Icons.format_list_bulleted,
                        label: _list ? l10n.revShowCards : l10n.revShowList,
                        size: 36,
                        tone: RoundKeyTone.light,
                        onPressed: () => setState(() => _list = !_list),
                      ),
              ),
            ),
            if (_list && queue.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                child: InstrumentSegments<bool>(
                  options: [
                    (value: false, label: l10n.revOneByOne),
                    (value: true, label: l10n.revList),
                  ],
                  value: _list,
                  onChanged: (v) => setState(() => _list = v),
                ),
              ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

/// The cards side by side: a finger across one turns to the draft before or after
/// it, and decides nothing (only Approva and Ignora decide). [index] is where the
/// screen wants to be; a finger moving the page reports it through [onPage]
/// instead, so the two agree.
class _CardPager extends StatefulWidget {
  const _CardPager({
    super.key,
    required this.count,
    required this.index,
    required this.onPage,
    required this.itemBuilder,
  });

  final int count;
  final int index;
  final ValueChanged<int> onPage;
  final IndexedWidgetBuilder itemBuilder;

  @override
  State<_CardPager> createState() => _CardPagerState();
}

class _CardPagerState extends State<_CardPager> {
  late PageController _controller = PageController(initialPage: widget.index);
  late int _page = widget.index;

  @override
  void didUpdateWidget(_CardPager old) {
    super.didUpdateWidget(old);
    // Something other than a finger moved the card (Annulla, a row of the list,
    // a draft that arrived ahead of this one, the one on the card decided): start
    // on it, never slide across the drafts in between. A new controller under a
    // new key, because a controller swapped in keeps the old one's position.
    if (widget.index != _page) {
      _page = widget.index;
      _controller.dispose();
      _controller = PageController(initialPage: _page);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PageView.builder(
    key: ObjectKey(_controller),
    controller: _controller,
    itemCount: widget.count,
    onPageChanged: (i) {
      _page = i;
      widget.onPage(i);
    },
    itemBuilder: widget.itemBuilder,
  );
}

/// What a draft is called where a name is wanted: its merchant, or for a message
/// that could not be read, the app it came from.
String _draftName(BuildContext context, PendingTransaction d) {
  if (draftNeed(d) != DraftNeed.unreadable) return draftTitle(d);
  final source = sourceName(d.source);
  return d.source == 'widiba'
      ? context.l10n.revRowEmail(source)
      : context.l10n.revRowNotification(source);
}

/// Every draft as a row on the white sheet: the name, where it came from (or what
/// it asks), the amount, and the key that books a ready one at once. "Approve the
/// N ready" books them all.
class _DraftList extends ConsumerWidget {
  const _DraftList({
    required this.queue,
    required this.now,
    required this.onOpen,
    required this.onApprove,
    required this.onApproveReady,
  });

  final List<PendingTransaction> queue;
  final DateTime now;
  final void Function(String id) onOpen;
  final Future<void> Function(PendingTransaction d) onApprove;
  final Future<void> Function(List<PendingTransaction> ready) onApproveReady;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final currency = ref.watch(currencyProvider);
    final ready = [
      for (final d in queue)
        if (draftNeed(d) == DraftNeed.none) d,
    ];

    String line(PendingTransaction d) {
      final source = sourceName(d.source);
      return switch (draftNeed(d)) {
        DraftNeed.none =>
          DateUtils.isSameDay(d.emailReceivedAt, now)
              ? l10n.revRowToday(source)
              : DateUtils.isSameDay(
                  d.emailReceivedAt,
                  now.subtract(const Duration(days: 1)),
                )
              ? l10n.revRowYesterday(source)
              : l10n.revFromDay(
                  source,
                  DateFormat('d MMM', locale).format(d.emailReceivedAt),
                ),
        DraftNeed.duplicate => l10n.txPossiblyAlreadyRecorded,
        DraftNeed.kind => l10n.revRowKind,
        DraftNeed.foreign => l10n.revRowForeign,
        DraftNeed.unreadable => l10n.revRowUnreadable,
      };
    }

    String amount(PendingTransaction d) {
      if (draftNeed(d) == DraftNeed.unreadable) return '—';
      if (draftForeignAmount(d) != null) return draftAmountLabel(d, currency);
      return '${d.parsedAmount < 0 ? '−' : '+'}'
          '${plainMoney(currency, d.parsedAmount.abs())}';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: t.sheet,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(32),
              ),
            ),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(22, 14, 14, 14),
              itemCount: queue.length,
              itemBuilder: (context, i) {
                final d = queue[i];
                final name = _draftName(context, d);
                return ReviewRow(
                  key: ReviewKeys.row(d.id),
                  name: name,
                  line: line(d),
                  asks: draftNeed(d).lit,
                  amount: amount(d),
                  onOpen: () => onOpen(d.id),
                  onApprove: () => onApprove(d),
                  approveKey: ReviewKeys.rowApprove(d.id),
                  approveLabel: l10n.revApproveRow(name),
                );
              },
            ),
          ),
        ),
        ColoredBox(
          key: ReviewKeys.listFoot,
          color: t.sheet,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              14,
              6,
              14,
              sheetBottomPadding(context),
            ),
            child: ready.isEmpty
                ? const SizedBox.shrink()
                : BarButton(
                    key: ReviewKeys.approveReady,
                    label: l10n.revApproveReady(ready.length),
                    wide: true,
                    onPressed: () => onApproveReady(ready),
                  ),
          ),
        ),
      ],
    );
  }
}

/// Nothing left to review: a zero, a lamp that is out, what the day came to and
/// where the drafts come from, so an empty screen reassures instead of looking
/// broken.
class _AllClear extends ConsumerWidget {
  const _AllClear({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    ref.watch(reviewTallyProvider);
    final tally = ref.read(reviewTallyProvider.notifier).today;
    final prefs = ref.watch(persistenceServiceProvider);
    final handled = tally.booked + tally.ignored;
    final sources = [
      (l10n.revSourceEmail, prefs.getEmailSyncEnabled(), true),
      (l10n.revSourceRevolut, prefs.getRevolutSyncEnabled(), false),
      (l10n.revSourcePayPal, prefs.getPayPalSyncEnabled(), false),
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(14, 0, 14, sheetBottomPadding(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  InstrumentDisplay(
                    label: toBeginningOfSentenceCase(
                      DateFormat('EEEE d MMMM', locale).format(now),
                    )!,
                    figure: '0',
                    title: l10n.revNothing,
                    figureStyle: StrumentoText.figureHero,
                    footer: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Divider(
                          height: 1,
                          thickness: 1,
                          color: t.soft.withValues(alpha: 0.2),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          handled == 0
                              ? l10n.revTallyNone
                              : l10n.revTally(tally.booked, tally.ignored),
                          style: StrumentoText.label.copyWith(color: t.soft),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: t.tile,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.revSources,
                            style: StrumentoText.label.copyWith(color: t.soft),
                          ),
                          const SizedBox(height: 4),
                          for (final (label, on, singular) in sources)
                            SourceRow(
                              key: ReviewKeys.source(label),
                              label: label,
                              on: on,
                              state: on
                                  ? (singular
                                        ? l10n.revOnSingular
                                        : l10n.revOnPlural)
                                  : (singular
                                        ? l10n.revOffSingular
                                        : l10n.revOffPlural),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Row(
            children: [
              TickStrip(
                ticks: List.filled(math.min(handled, 24), TickState.seen),
                keyOf: (i) => ValueKey('review-done-tick-$i'),
              ),
              const Spacer(),
              Text(
                l10n.revAllSeen,
                style: StrumentoText.label.copyWith(color: t.soft),
              ),
            ],
          ),
          const SizedBox(height: 4),
          BarButton(
            key: ReviewKeys.backHome,
            label: l10n.revBackHome,
            wide: true,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
    );
  }
}
