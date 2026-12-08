import 'package:flutter/material.dart';

import '../../../../core/format/app_format.dart';
import '../cubit/insights_state.dart';

/// One row of the spending breakdown: category, transaction count,
/// amount, share of the month's spending and a proportional bar.
class CategoryBreakdownRow extends StatelessWidget {
  const CategoryBreakdownRow({required this.breakdown, super.key});

  final CategoryBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    final count = breakdown.transactionCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              categoryLabel(breakdown.category),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              formatRupees(breakdown.amount),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$count ${count == 1 ? 'transaction' : 'transactions'}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              formatShare(breakdown.share),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: breakdown.share,
            backgroundColor:
                Theme.of(context).colorScheme.surfaceContainerHighest,
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}
