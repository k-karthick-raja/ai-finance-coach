import 'package:flutter/material.dart';

import '../../../../core/format/app_format.dart';
import '../../../../core/router/app_router.dart';
import '../../../expenses/domain/entities/transaction.dart';

/// The latest transactions, newest first.
class RecentTransactions extends StatelessWidget {
  const RecentTransactions({required this.transactions, super.key});

  final List<Transaction> transactions;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent transactions',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ...transactions.map(
              (transaction) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(transaction.title),
                          Text(
                            formatDayMonth(transaction.date),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      transaction.type == TransactionType.expense
                          ? '−${formatRupees(transaction.amount)}'
                          : '+${formatRupees(transaction.amount)}',
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRouter.transactions),
                child: const Text('View all'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
