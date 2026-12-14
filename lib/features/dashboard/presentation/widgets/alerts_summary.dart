import 'package:flutter/material.dart';

import '../../../../core/router/app_router.dart';

/// Low-balance alerts summary on the dashboard: how many checks need
/// attention, the most serious one, and a link to the alerts screen.
class AlertsSummary extends StatelessWidget {
  const AlertsSummary({
    required this.attentionCount,
    required this.topAlertTitle,
    super.key,
  });

  /// How many low-balance checks need attention.
  final int attentionCount;

  /// Headline of the most serious alert, when one needs attention.
  final String topAlertTitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  attentionCount == 0
                      ? Icons.check_circle
                      : Icons.warning_amber,
                  color: attentionCount == 0
                      ? Colors.green.shade700
                      : Colors.orange.shade800,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    attentionCount == 0
                        ? 'No low-balance warnings'
                        : '$attentionCount '
                            '${attentionCount == 1 ? 'thing needs' : 'things need'} '
                            'attention',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            if (attentionCount > 0) ...[
              const SizedBox(height: 8),
              Text(topAlertTitle),
            ],
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRouter.alerts),
                child: const Text('View alerts'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
