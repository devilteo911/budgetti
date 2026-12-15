import 'package:budgetti/core/widgets/skeleton.dart';
import 'package:flutter/material.dart';

class TransactionLedgerItemSkeleton extends StatelessWidget {
  const TransactionLedgerItemSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 13, 20, 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Skeleton(height: 40, width: 3, borderRadius: 2),
          const SizedBox(width: 13),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Skeleton(height: 14, width: 22, borderRadius: 3),
              SizedBox(height: 6),
              Skeleton(height: 8, width: 28, borderRadius: 3),
            ],
          ),
          const SizedBox(width: 12),
          const Skeleton(height: 36, width: 36, borderRadius: 12),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Skeleton(height: 14, width: 140),
                SizedBox(height: 8),
                Skeleton(height: 10, width: 80),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const Skeleton(height: 14, width: 64, borderRadius: 3),
        ],
      ),
    );
  }
}

/// The Home while it loads: the balance, the budget ruler, four keys, a sheet.
class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 16, 26, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Skeleton(height: 16, width: 130),
              Skeleton(height: 16, width: 70),
            ],
          ),
          const SizedBox(height: 36),
          const Skeleton(height: 14, width: 110),
          const SizedBox(height: 14),
          const Skeleton(height: 56, width: 250),
          const SizedBox(height: 40),
          const Skeleton(height: 16, width: 150),
          const SizedBox(height: 14),
          const Skeleton(height: 20, width: double.infinity),
          const SizedBox(height: 36),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              4,
              (_) => const Skeleton(height: 60, width: 60, borderRadius: 30),
            ),
          ),
        ],
      ),
    );
  }
}
