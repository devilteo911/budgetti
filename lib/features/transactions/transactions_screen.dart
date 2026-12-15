import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/toast.dart';
import 'package:budgetti/features/home/scaffold_with_nav_bar.dart'
    show DockMetrics;
import 'package:budgetti/models/transaction.dart';
import 'package:budgetti/features/transactions/add_transaction_screen.dart';
import 'package:budgetti/core/widgets/instrument/choice_sheet.dart';
import 'package:budgetti/features/transactions/widgets/transaction_list.dart';
import 'package:budgetti/features/transactions/widgets/movimenti_header.dart';
import 'package:budgetti/features/transactions/widgets/movimenti_filter_sheet.dart';
import 'package:budgetti/features/transactions/widgets/selection_bar.dart';
import 'package:budgetti/core/movimenti_rules.dart';
import 'package:budgetti/core/widgets/instrument/confirm_sheet.dart';
import 'package:budgetti/core/widgets/app_sheet.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  /// [now] pins "today" for a test; the clock when null.
  const TransactionsScreen({super.key, this.now});

  final DateTime? now;

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(paginatedTransactionsProvider.notifier).loadMore();
    }
  }

  /// Asks first, naming how many and which, and deletes only once it is
  /// confirmed. The rows are the selected ones still in the list, in its order.
  Future<void> _deleteSelected(List<Transaction> transactions) async {
    final selected = ref.read(transactionSelectionProvider);
    final rows = [
      for (final t in transactions)
        if (selected.contains(t.id)) t,
    ];
    if (rows.isEmpty) return;

    final l10n = context.l10n;
    final currency = ref.read(currencyProvider);
    final summary = deleteSummary(rows);
    final names = summary.shown.length == 1 && summary.more == 0
        ? summary.shown.single
        : summary.more > 0
        ? l10n.movNamesMore(summary.shown.join(', '), summary.more)
        : l10n.movNamesJoin(
            summary.shown.take(summary.shown.length - 1).join(', '),
            summary.shown.last,
          );
    final confirm = await showConfirmSheet(
      context,
      title: l10n.movDeleteTitle(rows.length),
      body: l10n.movDeleteBody(
        names,
        '${summary.total < 0 ? '−' : ''}${currency.format(summary.total.abs())}',
      ),
      cancelLabel: l10n.commonCancel,
      confirmLabel: l10n.commonDelete,
    );
    if (!confirm || !mounted) return;

    try {
      await ref.read(financeServiceProvider).deleteTransactions([
        for (final t in rows) t.id,
      ]);
      ref.read(transactionSelectionProvider.notifier).clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          instrumentToast(
            context,
            l10n.txError(errorText(context, e)),
            clearance: DockMetrics.clearance(context),
          ),
        );
      }
    }
  }

  void _showFilterSheet() {
    showAppSheet(
      context,
      isScrollControlled: true,
      builder: (context) => MovimentiFilterSheet(now: widget.now),
    );
  }

  Future<void> _showWalletFilterSheet() async {
    final accounts = ref.read(accountsProvider).value ?? const [];
    if (accounts.isEmpty) return;
    final l10n = context.l10n;
    final currency = ref.read(currencyProvider);
    final picked = await showChoiceSheet(
      context,
      title: l10n.txFilterByWallet,
      noneLabel: l10n.txAllWallets,
      selectedId: ref.read(selectedWalletIdProvider),
      options: [
        for (final a in accounts)
          ChoiceOption(
            id: a.id,
            title: a.name,
            amount: currency.format(a.balance),
          ),
      ],
    );
    if (picked == null || !mounted) return;
    ref.read(selectedWalletIdProvider.notifier).set(picked.id);
  }

  void _showAdd() => openAddTransaction(context);

  Future<void> _refresh() async {
    final notifier = ref.read(paginatedTransactionsProvider.notifier);
    final tasks = <Future>[
      notifier.refresh(),
      ref.read(financeServiceProvider).syncSheets(),
      // The pull is what brings in the other device's rows; the
      // notifier hears about them through the table listener.
      performPocketBaseSync(ref),
    ];
    final persistence = ref.read(persistenceServiceProvider);
    if (persistence.getEmailSyncEnabled()) {
      tasks.add(
        ref
            .read(bankSyncServiceProvider)
            .sync(days: persistence.getEmailSyncWindowDays()),
      );
    }
    if (persistence.notificationSyncEnabled) {
      tasks.add(ref.read(bankSyncServiceProvider).syncNotifications());
    }
    await Future.wait(tasks);
  }

  @override
  Widget build(BuildContext context) {
    final paginatedState = ref.watch(paginatedTransactionsProvider);
    final transactions = paginatedState.transactions;
    final scheme = Theme.of(context).colorScheme;
    final selectedIds = ref.watch(transactionSelectionProvider);
    final selecting = selectedIds.isNotEmpty;
    final holdsBack = ref.watch(movimentiHoldsBackProvider);
    final allSelected =
        transactions.isNotEmpty &&
        transactions.every((t) => selectedIds.contains(t.id));

    return PopScope(
      // Back ends a selection, then clears a search, before it leaves the tab.
      canPop: !holdsBack,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (selecting) {
          ref.read(transactionSelectionProvider.notifier).clear();
        } else {
          ref.read(transactionSearchProvider.notifier).close();
        }
      },
      child: Scaffold(
        // the sheet of the list is this surface; the head lays the body over it
        backgroundColor: StrumentoTokens.of(context).sheet,
        bottomNavigationBar: selecting
            ? SelectionBar(
                allSelected: allSelected,
                // ponytail: "all" is the rows loaded so far, a page at a time
                onToggleAll: () {
                  final notifier = ref.read(
                    transactionSelectionProvider.notifier,
                  );
                  allSelected
                      ? notifier.clear()
                      : notifier.selectAll(transactions.map((t) => t.id));
                },
                onDelete: () => _deleteSelected(transactions),
              )
            : null,
        body: RefreshIndicator(
          onRefresh: _refresh,
          color: scheme.primary,
          backgroundColor: scheme.surfaceContainer,
          child: TransactionList(
            transactions: transactions,
            paginatedState: paginatedState,
            scrollController: _scrollController,
            selectedIds: selectedIds,
            onToggleSelection: ref
                .read(transactionSelectionProvider.notifier)
                .toggle,
            onAdd: _showAdd,
            now: widget.now,
            header: selecting
                ? SelectionHeader(
                    count: selectedIds.length,
                    onClose: ref
                        .read(transactionSelectionProvider.notifier)
                        .clear,
                  )
                : MovimentiHeader(
                    now: widget.now,
                    onFilter: _showFilterSheet,
                    onAccount: _showWalletFilterSheet,
                  ),
          ),
        ),
      ),
    );
  }
}
