import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/constants/category_icons.dart' show categoryIcon;
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/figure.dart';
import 'package:budgetti/features/transactions/widgets/day_label.dart';
import 'package:budgetti/features/transactions/widgets/receivable_badge.dart';
import 'package:budgetti/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Left and right edge of every row of the list, the header's margin.
const double kLedgerInset = 26;

/// Every row is this tall, its hairline included, no exceptions — a row with a
/// share line must not be taller than one without, or the list loses its rhythm.
const double kLedgerRowHeight = 61;

/// One movement of the list: the icon of its category in a neutral disc (no
/// category colour), its name, a line under it, and what it came to. The line
/// is the category and the account, or — for a shared expense or a
/// reimbursement — what is still owed on it; [showDate] puts the date first
/// where the group names no day. The amount is the row's own, raw: a shared
/// expense says what the owner's part is underneath.
class TransactionLedgerItem extends ConsumerWidget {
  const TransactionLedgerItem({
    super.key,
    required this.transaction,
    this.isSelected = false,
    this.showDate = false,
    this.now,
    this.onTap,
    this.onLongPress,
  });

  final Transaction transaction;
  final bool isSelected;
  final bool showDate;

  /// Pins "today" for a test; the clock when null.
  final DateTime? now;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final categoryIcons = ref.watch(categoryIconCacheProvider);
    final accountMap = ref.watch(accountMapProvider);
    final currency = ref.watch(currencyProvider);
    final receivables =
        ref.watch(receivablesProvider).value ?? const <String, Receivable>{};

    final isTransfer = transaction.type == 'transfer';
    final isIncome = transaction.isIncome;
    final icon = isTransfer
        ? Icons.swap_horiz
        : categoryIcons[transaction.category] ??
              categoryIcon(transaction.category, isIncome: isIncome);

    final plain = plainMoney(currency, transaction.amount.abs());
    final amount = isTransfer
        ? plain
        : isIncome
        ? '+$plain'
        : '−$plain';
    final shared = transaction.isExpense && transaction.othersShare > 0;
    final own = shared
        ? plainMoney(currency, ownShare(transaction).abs())
        : null;

    final tag = shareTag(l10n, currency, transaction, receivables);
    final account = accountMap.length > 1
        ? accountMap[transaction.accountId]?.name
        : null;
    final lead = showDate
        ? dayShort(context, transaction.date, now ?? DateTime.now())
        : transaction.category;
    final line = [lead, ?account].join(', ');
    final soft = StrumentoText.label.copyWith(color: t.soft, height: 1.15);

    // The sheet is the scaffold's own surface, so a row has no ground of its own
    // (two boxes meeting at a fractional pixel would leave a hairline between
    // them), and its rule stops short of the edges, as on the board.
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          height: kLedgerRowHeight,
          margin: const EdgeInsets.symmetric(horizontal: kLedgerInset),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: t.soft.withValues(alpha: 0.15)),
            ),
          ),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  // the board's disc: the ink, a little of it, on the sheet
                  color: isSelected ? t.keyFace : t.ink.withValues(alpha: 0.07),
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(
                  dimension: 40,
                  child: Icon(
                    isSelected ? Icons.check : icon,
                    size: 18,
                    color: isSelected ? t.onKey : t.ink,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.description.isEmpty
                            ? '—'
                            : transaction.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: StrumentoText.value.copyWith(
                          color: t.ink,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (tag != null)
                        ShareTagLine(
                          // a list grouped by month has no day header: the date stays
                          lead: showDate ? line : '',
                          tag: tag,
                          style: soft,
                          tagColor: t.soft,
                        )
                      else
                        Text(
                          line,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: soft,
                        ),
                    ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    amount,
                    style: StrumentoText.value.copyWith(
                      color: t.ink,
                      height: 1.15,
                    ),
                  ),
                  if (own != null) ...[
                    Text(
                      l10n.movOwnShare(own),
                      style: StrumentoText.label.copyWith(
                        color: t.soft,
                        fontSize: 12,
                        height: 1.15,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
