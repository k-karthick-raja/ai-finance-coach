import 'package:flutter/material.dart';

import '../../../../core/format/app_format.dart';
import '../../../../core/router/app_router.dart';
import '../../../expenses/domain/entities/bill.dart';
import '../../domain/entities/bill_plan.dart';

/// Bill planner: upcoming bills in due-date order, what they add up
/// to, and whether the spending account can cover them.
class BillPlanCard extends StatelessWidget {
  const BillPlanCard({required this.plan, super.key});

  /// Upcoming bills and the coverage check.
  final BillPlan plan;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bill planner',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              plan.totalDue > 0
                  ? '${formatRupees(plan.totalDue)} due in the next 30 days'
                  : 'No bills due in the next 30 days',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            for (final bill in plan.upcomingBills)
              _BillRow(bill: bill, asOf: plan.asOf),
            for (final bill in plan.paidBills)
              _BillRow(bill: bill, asOf: plan.asOf, paid: true),
            if (plan.totalDue > 0) ...[
              const SizedBox(height: 12),
              Text(_coverageLine()),
            ],
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRouter.alerts),
                child: const Text('See alerts'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Whether the spending account covers the upcoming bills, with the
  /// projected balance after they are paid.
  String _coverageLine() {
    final projected =
        'Projected balance after bills: '
        '${formatRupees(plan.projectedBalance)}.';
    final name = plan.spendingAccountName;
    final balance = plan.spendingBalance;
    if (name == null || balance == null) {
      return projected;
    }
    if (plan.shortfall > 0) {
      return '$name has ${formatRupees(balance)} — '
          '${formatRupees(plan.shortfall)} short. $projected';
    }
    return '$name has ${formatRupees(balance)} and covers these bills. '
        '$projected';
  }
}

/// One bill: name and due date on the left, amount on the right. Paid
/// bills are greyed and marked Paid.
class _BillRow extends StatelessWidget {
  const _BillRow({required this.bill, required this.asOf, this.paid = false});

  final Bill bill;
  final DateTime asOf;
  final bool paid;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: paid ? Colors.grey.shade600 : null,
        );
    final nameStyle = paid
        ? Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(color: Colors.grey.shade600)
        : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(bill.name, style: nameStyle),
                Text(
                  paid ? 'Paid' : _dueLabel(),
                  style: muted,
                ),
              ],
            ),
          ),
          Text(formatRupees(bill.amount), style: nameStyle),
        ],
      ),
    );
  }

  /// Due date with the days left, e.g. `2 Dec · in 12 days`.
  String _dueLabel() {
    final days = bill.dueDate.difference(asOf).inDays;
    final date = formatDayMonth(bill.dueDate);
    if (days < 0) {
      return '$date · overdue by ${-days} ${-days == 1 ? 'day' : 'days'}';
    }
    if (days == 0) {
      return '$date · due today';
    }
    return '$date · in $days ${days == 1 ? 'day' : 'days'}';
  }
}
