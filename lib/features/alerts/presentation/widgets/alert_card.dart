import 'package:flutter/material.dart';

import '../../domain/entities/finance_alert.dart';

/// One low-balance check: severity, headline, the figures behind it,
/// what to do, and the rule that produced it.
class AlertCard extends StatelessWidget {
  const AlertCard({required this.alert, super.key});

  final FinanceAlert alert;

  @override
  Widget build(BuildContext context) {
    final (label, icon, color) = switch (alert.severity) {
      FinanceAlertSeverity.critical => (
          'Critical',
          Icons.error,
          Theme.of(context).colorScheme.error,
        ),
      FinanceAlertSeverity.warning => (
          'Warning',
          Icons.warning_amber,
          Colors.orange.shade800,
        ),
      FinanceAlertSeverity.watch => (
          'Watch',
          Icons.visibility,
          Colors.amber.shade800,
        ),
      FinanceAlertSeverity.onTrack => (
          'On track',
          Icons.check_circle,
          Colors.green.shade700,
        ),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(color: color),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              alert.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(alert.message),
            const SizedBox(height: 8),
            Text('Action: ${alert.action}'),
            const SizedBox(height: 4),
            Text(
              'Why: ${alert.explanation}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
