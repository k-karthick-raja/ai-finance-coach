import 'package:flutter/material.dart';

import '../../../../core/format/app_format.dart';
import '../../../../core/router/app_router.dart';
import '../cubit/dashboard_state.dart';

/// This-month spending against income, with the biggest categories first.
class SpendingSummary extends StatelessWidget {
  const SpendingSummary({
    required this.summaryMonth,
    required this.monthIncome,
    required this.monthExpense,
    required this.topCategories,
    super.key,
  });

  final DateTime summaryMonth;
  final double monthIncome;
  final double monthExpense;
  final List<CategorySpending> topCategories;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${formatMonthYear(summaryMonth)} spending',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              formatRupees(monthExpense),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text('of ${formatRupees(monthIncome)} in'),
            const SizedBox(height: 12),
            ...topCategories.map(
              (spending) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(categoryLabel(spending.category)),
                    Text(formatRupees(spending.amount)),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRouter.insights),
                child: const Text('See full breakdown'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
