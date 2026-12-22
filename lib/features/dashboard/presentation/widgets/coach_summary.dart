import 'package:flutter/material.dart';

import '../../../../core/router/app_router.dart';

/// Coach tips entry on the dashboard: the most urgent tip, and a link
/// to the coach screen.
class CoachSummary extends StatelessWidget {
  const CoachSummary({
    required this.tipCount,
    required this.topTipTitle,
    super.key,
  });

  /// How many coach tips there are right now.
  final int tipCount;

  /// Headline of the most urgent tip.
  final String topTipTitle;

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
                const Icon(Icons.lightbulb_outline, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tipCount == 1
                        ? 'Coach tip'
                        : 'Coach tips ($tipCount)',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(topTipTitle),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRouter.coach),
                child: const Text('View tips'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
