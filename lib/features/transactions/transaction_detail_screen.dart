import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/features/transactions/widgets/add_panels.dart'
    show reimburseTitle;
import 'package:budgetti/features/transactions/widgets/detail_parts.dart';
import 'package:budgetti/features/transactions/widgets/transaction_page.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The page of a transaction, and the ones beside it: a swipe (or the keys at
/// the foot) turns to the previous and the next of [transactions].
class TransactionDetailScreen extends ConsumerStatefulWidget {
  const TransactionDetailScreen({
    super.key,
    required this.transactions,
    required this.initialIndex,
    this.now,
  });

  final List<Transaction> transactions;
  final int initialIndex;

  /// Today, for the tests; the clock otherwise.
  final DateTime? now;

  @override
  ConsumerState<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState
    extends ConsumerState<TransactionDetailScreen> {
  late final PageController _pageController = PageController(
    initialPage: widget.initialIndex,
  );
  late final List<Transaction> _rows = List.of(widget.transactions);

  /// A dial on the open page: a finger turning it must not turn the page.
  final _locked = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _pageController.dispose();
    _locked.dispose();
    super.dispose();
  }

  void _go(int index) => _pageController.animateToPage(
    index,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final material = MaterialLocalizations.of(context);
    return Scaffold(
      backgroundColor: StrumentoTokens.of(context).body,
      body: ValueListenableBuilder<bool>(
        valueListenable: _locked,
        builder: (context, locked, _) => PageView.builder(
          controller: _pageController,
          physics: locked ? const NeverScrollableScrollPhysics() : null,
          itemCount: _rows.length,
          itemBuilder: (context, i) => TransactionPage(
            // A new row keeps the state of the page it is on (an open panel).
            key: ValueKey(_rows[i].id),
            transaction: _rows[i],
            now: widget.now,
            pagingLocked: _locked,
            onTransactionUpdated: (updated) =>
                setState(() => _rows[i] = updated),
            pager: PagerRow(
              previous: i > 0 ? reimburseTitle(_rows[i - 1]) : null,
              next: i < _rows.length - 1 ? reimburseTitle(_rows[i + 1]) : null,
              position: l10n.detPosition(i + 1, _rows.length),
              previousLabel: material.previousPageTooltip,
              nextLabel: material.nextPageTooltip,
              onPrevious: i > 0 ? () => _go(i - 1) : null,
              onNext: i < _rows.length - 1 ? () => _go(i + 1) : null,
            ),
          ),
        ),
      ),
    );
  }
}
