import 'package:flutter/material.dart';

import '../../../expenses/domain/entities/account.dart';
import '../../../../core/format/app_format.dart';

/// Total balance across the demo accounts, with each account listed.
class BalanceCard extends StatelessWidget {
  const BalanceCard({
    required this.accounts,
    required this.totalBalance,
    super.key,
  });

  final List<Account> accounts;
  final double totalBalance;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total balance',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Chip(
                  label: Text('Demo data'),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              formatRupees(totalBalance),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            ...accounts.map(
              (account) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${account.name} · ${account.type}'),
                    Text(formatRupees(account.balance)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
