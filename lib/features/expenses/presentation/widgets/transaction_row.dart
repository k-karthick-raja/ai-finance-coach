import 'package:flutter/material.dart';

import '../../domain/entities/transaction.dart';
import '../transactions_format.dart';

/// One row in the transactions list: title, date and amount.
///
/// Income shows in green with a +, expenses with a −.
class TransactionRow extends StatelessWidget {
  const TransactionRow({required this.transaction, this.onTap, super.key});

  final Transaction transaction;

  /// Opens the edit form for this transaction, when set.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    return ListTile(
      onTap: onTap,
      title: Text(transaction.title),
      subtitle: Text(formatDate(transaction.date)),
      trailing: Text(
        '${isIncome ? '+' : '−'}${formatRupees(transaction.amount)}',
        style: TextStyle(
          color: isIncome ? Colors.green : null,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
