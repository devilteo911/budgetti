import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/skeleton.dart';
import 'package:budgetti/features/transactions/widgets/transaction_ledger_item.dart'
    show kLedgerInset, kLedgerRowHeight;
import 'package:flutter/material.dart';

/// The shape of what is arriving, no spinner: two groups of three rows on the
/// white sheet (KitStati, *Caricamento*). Every list that waits on a read says
/// so with this, so the sheet does not jump when the rows come.
class SheetSkeleton extends StatelessWidget {
  /// [groups] is how many of the two groups to draw: the page of a list still to
  /// come at its foot is one.
  const SheetSkeleton({super.key, this.groups = 2});

  final int groups;

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    // opaque on the sheet: the shimmer paints its gradient over the bars, and a
    // translucent one would stack on them
    final bar = Color.alphaBlend(t.ink.withValues(alpha: 0.09), t.sheet);
    Widget row(double title, double sub) => Container(
      height: kLedgerRowHeight,
      margin: const EdgeInsets.symmetric(horizontal: kLedgerInset),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: t.soft.withValues(alpha: 0.15)),
        ),
      ),
      child: Row(
        children: [
          Skeleton(height: 40, width: 40, borderRadius: 20, color: bar),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Skeleton(height: 8, width: title, borderRadius: 4, color: bar),
                const SizedBox(height: 9),
                Skeleton(height: 8, width: sub, borderRadius: 4, color: bar),
              ],
            ),
          ),
          Skeleton(height: 8, width: 58, borderRadius: 4, color: bar),
        ],
      ),
    );
    Widget head() => Padding(
      padding: const EdgeInsets.fromLTRB(kLedgerInset, 16, kLedgerInset, 14),
      child: Skeleton(height: 8, width: 56, borderRadius: 4, color: bar),
    );
    return ShimmerLoading(
      baseColor: bar,
      highlightColor: Color.alphaBlend(t.ink.withValues(alpha: 0.05), t.sheet),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final g in _groups.take(groups)) ...[
            head(),
            for (final (title, sub) in g) row(title, sub),
          ],
        ],
      ),
    );
  }
}

/// The bars' widths, a group of three rows each: title and line under it.
const _groups = [
  [(110.0, 150.0), (130.0, 120.0), (90.0, 140.0)],
  [(120.0, 110.0), (100.0, 150.0), (140.0, 130.0)],
];
