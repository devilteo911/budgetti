import 'package:budgetti/core/detail_rules.dart' show giveUpPreview, shareParts;
import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/bar_button.dart';
import 'package:budgetti/core/widgets/instrument/display.dart';
import 'package:budgetti/core/widgets/instrument/error_state.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/sheet_skeleton.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/features/transactions/transaction_detail_screen.dart';
import 'package:budgetti/features/transactions/widgets/add_panels.dart'
    show reimburseTitle;
import 'package:budgetti/features/transactions/widgets/detail_parts.dart'
    show ShareBar;
import 'package:budgetti/features/transactions/widgets/detail_sheets.dart'
    show showGiveUpSheet, showLinkReimbursementSheet;
import 'package:budgetti/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// The keys of the screen, for the tests that follow a row to the ledger.
class ReceiveKeys {
  ReceiveKeys._();

  static Key row(String id) => Key('receive-row-$id');
  static Key link(String id) => Key('receive-link-$id');
  static Key giveUp(String id) => Key('receive-give-up-$id');

  /// The others' share: what came back filled, what is missing an outline.
  static Key bar(String id) => Key('receive-bar-$id');
}

/// *Da ricevere*: what the others still owe, a shared expense a row, with the
/// total on the display. Every figure is `receivable` on the raw, unwindowed rows
/// ([toReceiveProvider]); a settled expense, or one with a reimbursement surplus,
/// is not in it. No lamp: money that is owed is expected, not a decision.
class ToReceiveScreen extends ConsumerStatefulWidget {
  const ToReceiveScreen({super.key, this.now});

  /// Today, for the tests; the clock otherwise.
  final DateTime? now;

  @override
  ConsumerState<ToReceiveScreen> createState() => _ToReceiveScreenState();
}

class _ToReceiveScreenState extends ConsumerState<ToReceiveScreen> {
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
    // screen with its Annulla pointing at nothing (after the frame, because a
    // screen leaving cannot ask its ancestor to rebuild).
    final messenger = _messenger;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (messenger != null && messenger.mounted) messenger.clearSnackBars();
    });
    super.dispose();
  }

  void _say(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(instrumentToast(context, message));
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

  void _open(Transaction expense) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => TransactionDetailScreen(
        transactions: [expense],
        initialIndex: 0,
        now: widget.now,
      ),
    ),
  );

  Future<void> _link(Transaction expense, double outstanding) async {
    final l10n = context.l10n;
    final finance = ref.read(financeServiceProvider);
    // ponytail: the 12-month ledger, as on the page; an older income is
    // linked from its own page. Both are watched by build, so they are loaded
    // by now; not yet, and "no free income" would be a lie.
    final incomes = ref.read(transactionsProvider(null)).value;
    final accounts = ref.read(accountsProvider).value;
    if (incomes == null || accounts == null) return;
    final picked = await showLinkReimbursementSheet(
      context,
      outstanding: outstanding,
      incomes: incomes,
      currency: ref.read(currencyProvider),
      accountName: (id) =>
          accounts.where((a) => a.id == id).map((a) => a.name).firstOrNull ??
          '—',
      now: _now,
    );
    if (picked == null || !mounted) return;
    if (!await _guard(() => finance.linkReimbursement(picked, expense.id))) {
      return;
    }
    _say(l10n.detLinked);
  }

  Future<void> _giveUp(Transaction expense) async {
    // Not loaded yet: without the reimbursements received, the share written
    // would be 0, giving those up too. The next touch finds them.
    final rows = ref.read(shareTransactionsProvider).value;
    if (rows == null) return;
    // The stored row, not the screen's copy: a sync may have moved it on.
    final current =
        rows.where((t) => t.id == expense.id).firstOrNull ?? expense;
    final yes = await showGiveUpSheet(
      context,
      preview: giveUpPreview(current, rows),
      title: reimburseTitle(current),
      currency: ref.read(currencyProvider),
    );
    if (!yes || !mounted) return;
    await _guard(
      () => ref
          .read(financeServiceProvider)
          .updateTransaction(
            current.copyWith(othersShare: writeOffShare(current, rows)),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final currency = ref.watch(currencyProvider);
    final dataAsync = ref.watch(toReceiveProvider);
    final data = dataAsync.value;
    final byId = ref.watch(receivablesProvider).value ?? const {};
    // not drawn, only kept alive and loaded for the link sheet
    ref.watch(transactionsProvider(null));
    ref.watch(accountsProvider);
    final expenses = data?.expenses ?? const <Transaction>[];

    String day(DateTime d) => DateFormat(
      d.year == _now.year ? 'd MMMM' : 'd MMMM y',
      locale,
    ).format(d);

    return Scaffold(
      backgroundColor: t.body,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: InstrumentHeader(title: l10n.dashToReceive),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: InstrumentDisplay(
                label: l10n.rcvOwe,
                // no figure while the rows load: the dashes, not a false zero
                figure: data == null ? null : plainMoney(currency, data.total),
                unit: currency.currencySymbol,
                figureStyle: StrumentoText.figureHero,
                caption: expenses.isEmpty ? null : l10n.rcvOn(expenses.length),
              ),
            ),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.sheet,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(32),
                  ),
                ),
                child: data == null
                    ? dataAsync.hasError
                          ? Padding(
                              padding: const EdgeInsets.all(24),
                              child: ErrorState(
                                error: dataAsync.error!,
                                compact: true,
                                onRetry: () =>
                                    ref.invalidate(shareTransactionsProvider),
                              ),
                            )
                          : const SheetSkeleton()
                    : expenses.isEmpty
                    ? const _Nothing()
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(24, 6, 24, 24),
                        itemCount: expenses.length,
                        itemBuilder: (context, i) {
                          final e = expenses[i];
                          // toReceiveProvider derives from receivablesProvider: same rows
                          final r = byId[e.id]!;
                          final parts = shareParts(e, r);
                          return ReceiveRow(
                            key: ReceiveKeys.row(e.id),
                            id: e.id,
                            title: reimburseTitle(e),
                            amount: plainMoney(currency, r.outstanding),
                            line: r.received < 0.005
                                ? l10n.rcvLineNone(
                                    day(e.date),
                                    plainMoney(currency, r.owed),
                                  )
                                : l10n.rcvLine(
                                    day(e.date),
                                    plainMoney(currency, r.owed),
                                    plainMoney(currency, r.received),
                                  ),
                            received: parts.received,
                            missing: parts.missing,
                            onOpen: () => _open(e),
                            onLink: () => _link(e, r.outstanding),
                            onGiveUp: () => _giveUp(e),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One shared expense: its name and what is missing, when it was and what came
/// back, a bar of the others' share (the part that came back filled, the part
/// still missing an outline), and the two things to do about it.
class ReceiveRow extends StatelessWidget {
  const ReceiveRow({
    super.key,
    required this.id,
    required this.title,
    required this.amount,
    required this.line,
    required this.received,
    required this.missing,
    required this.onOpen,
    required this.onLink,
    required this.onGiveUp,
  });

  final String id;
  final String title;
  final String amount;
  final String line;

  /// Euros of the others' share that came back, and that are still missing.
  final double received;
  final double missing;
  final VoidCallback onOpen;
  final VoidCallback onLink;
  final VoidCallback onGiveUp;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final name = StrumentoText.value.copyWith(
      fontWeight: FontWeight.w600,
      color: t.ink,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            button: true,
            label: '$title, $amount. $line',
            onTap: onOpen,
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onOpen,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: name,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(amount, maxLines: 1, style: name),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    line,
                    style: StrumentoText.label.copyWith(color: t.soft),
                  ),
                  const SizedBox(height: 8),
                  ShareBar(
                    key: ReceiveKeys.bar(id),
                    // nothing of the owner's own in this bar: the others' share
                    parts: (
                      own: 0,
                      received: received,
                      missing: missing,
                      surplus: 0,
                    ),
                    receivedColor: t.ink,
                    thickness: 8,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // the board's 139 and 195 of a 336 row, as 5 to 7
              Expanded(
                flex: 5,
                child: BarButton(
                  key: ReceiveKeys.link(id),
                  label: l10n.txAttach,
                  tone: BarButtonTone.dark,
                  onSheet: true,
                  onPressed: onLink,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 7,
                child: BarButton(
                  key: ReceiveKeys.giveUp(id),
                  label: l10n.txGiveUpRest,
                  tone: BarButtonTone.secondary,
                  onSheet: true,
                  onPressed: onGiveUp,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(
            height: 1,
            thickness: 1,
            color: t.soft.withValues(alpha: 0.2),
          ),
        ],
      ),
    );
  }
}

/// Nothing is owed: the sheet says so and what makes something appear here.
class _Nothing extends StatelessWidget {
  const _Nothing();

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 50, 24, 24),
      child: Column(
        children: [
          Text(
            l10n.rcvEmptyTitle,
            textAlign: TextAlign.center,
            style: StrumentoText.section.copyWith(color: t.ink),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.rcvEmptyBody,
            textAlign: TextAlign.center,
            style: StrumentoText.detail.copyWith(color: t.soft),
          ),
        ],
      ),
    );
  }
}
