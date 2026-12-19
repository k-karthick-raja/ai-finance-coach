import 'package:flutter/material.dart';

import '../../../../core/format/app_format.dart';
import '../../../../core/router/app_router.dart';

/// EMI & bill planner entry on the dashboard: what is due soon, and a
/// link to the planner screen.
class PlannerSummary extends StatelessWidget {
  const PlannerSummary({
    required this.billsDueTotal,
    required this.lastDueDate,
    super.key,
  });

  /// Unpaid bills due within the horizon, from the alert checks.
  final double billsDueTotal;

  /// Due date of the last upcoming bill, when there is one.
  final DateTime? lastDueDate;

  @override
  Widget build(BuildContext context) {
    final dueDate = lastDueDate;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.calculate, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'EMI & bill planner',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              billsDueTotal > 0 && dueDate != null
                  ? '${formatRupees(billsDueTotal)} in bills due by '
                      '${formatDayMonth(dueDate)} · '
                      'Check an EMI before you borrow'
                  : 'Check an EMI before you borrow',
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRouter.planner),
                child: const Text('Open planner'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
