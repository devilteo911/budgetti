import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/error_text.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:budgetti/features/transactions/add_transaction_modal.dart';
import 'package:budgetti/features/transactions/transaction_filter_sheet.dart';
import 'package:budgetti/core/widgets/wallet_picker_sheet.dart';
import 'package:budgetti/features/transactions/widgets/transaction_list.dart';
import 'package:budgetti/features/transactions/widgets/movimenti_header.dart';
import 'package:budgetti/features/transactions/widgets/transaction_app_bar.dart';
import 'package:budgetti/core/widgets/app_sheet.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  /// [now] pins "today" for a test; the clock when null.
  const TransactionsScreen({super.key, this.now});

  final DateTime? now;

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final Set<String> _selectedIds = {};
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

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  Future<void> _deleteSelected() async {
    final count = _selectedIds.length;
    if (count == 0) return;

    final scheme = Theme.of(context).colorScheme;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.txDeleteTransactionsTitle),
        content: Text(context.l10n.txDeleteConfirm(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              context.l10n.commonDelete,
              style: TextStyle(color: scheme.error),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ref
            .read(financeServiceProvider)
            .deleteTransactions(_selectedIds.toList());
        setState(() {
          _selectedIds.clear();
        });
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.txError(errorText(context, e))),
            ),
          );
        }
      }
    }
  }

  void _editSelected(List<Transaction> allTransactions) {
    if (_selectedIds.length != 1) return;

    final transactionToEdit = allTransactions.firstWhere(
      (t) => _selectedIds.contains(t.id),
    );

    showAppSheet(
      context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => AddTransactionModal(transaction: transactionToEdit),
    ).then((_) {
      setState(() => _selectedIds.clear());
    });
  }

  void _showFilterSheet() {
    showAppSheet(
      context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => const TransactionFilterSheet(),
    );
  }

  void _showWalletFilterSheet() {
    showAppSheet(
      context,
      builder: (context) => WalletPickerSheet(
        title: context.l10n.txFilterByWallet,
        selectedWalletId: ref.watch(selectedWalletIdProvider),
        showAllWalletsOption: true,
        onWalletSelected: (account) {
          ref.read(selectedWalletIdProvider.notifier).set(account?.id);
        },
      ),
    );
  }

  void _showAdd() {
    showAppSheet(
      context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => const AddTransactionModal(),
    );
  }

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
    final searching = (ref.watch(transactionSearchProvider) ?? '').isNotEmpty;

    return PopScope(
      // Back clears a search before it leaves the tab.
      canPop: !searching,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) ref.read(transactionSearchProvider.notifier).close();
      },
      child: Scaffold(
        // the sheet of the list is this surface; the head lays the body over it
        backgroundColor: StrumentoTokens.of(context).sheet,
        appBar: _selectedIds.isEmpty
            ? null
            : SelectionAppBar(
                allTransactions: transactions,
                selectedIds: _selectedIds,
                onClearSelection: () => setState(() => _selectedIds.clear()),
                onDeleteSelected: _deleteSelected,
                onEditSelected: _editSelected,
                onSelectAll: () {
                  setState(() {
                    final allIds = transactions.map((t) => t.id).toSet();
                    if (_selectedIds.length == transactions.length &&
                        _selectedIds.containsAll(allIds)) {
                      _selectedIds.clear();
                    } else {
                      _selectedIds.addAll(allIds);
                    }
                  });
                },
              ),
        body: RefreshIndicator(
          onRefresh: _refresh,
          color: scheme.primary,
          backgroundColor: scheme.surfaceContainer,
          child: TransactionList(
            transactions: transactions,
            paginatedState: paginatedState,
            scrollController: _scrollController,
            selectedIds: _selectedIds,
            onToggleSelection: _toggleSelection,
            onAdd: _showAdd,
            now: widget.now,
            header: MovimentiHeader(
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
