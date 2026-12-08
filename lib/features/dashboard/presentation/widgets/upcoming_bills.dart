import 'package:flutter/material.dart';

import '../../../expenses/domain/entities/bill.dart';
import '../../../../core/format/app_format.dart';

/// Bills still to pay, soonest due first, with paid bills listed below.
class UpcomingBills extends StatelessWidget {
  const UpcomingBills({
    required this.unpaidBills,
    required this.unpaidBillsTotal,
    required this.paidBills,
    super.key,
  });

  final List<Bill> unpaidBills;
  final double unpaidBillsTotal;
  final List<Bill> paidBills;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Upcoming bills',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              formatRupees(unpaidBillsTotal),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const Text('to pay'),
            const SizedBox(height: 12),
            ...unpaidBills.map((bill) => _BillRow(bill: bill)),
            if (paidBills.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Paid',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              ...paidBills.map((bill) => _BillRow(bill: bill, paid: true)),
            ],
          ],
        ),
      ),
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow({required this.bill, this.paid = false});

  final Bill bill;
  final bool paid;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(bill.name),
                Text(
                  paid ? 'Paid' : 'Due ${formatDayMonth(bill.dueDate)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Text(formatRupees(bill.amount)),
        ],
      ),
    );
  }
}
