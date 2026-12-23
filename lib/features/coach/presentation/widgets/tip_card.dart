import 'package:flutter/material.dart';

import '../../domain/entities/coach_tip.dart';

/// One coach tip: headline, the exact figure behind it, and the one
/// action to take.
class TipCard extends StatelessWidget {
  const TipCard({required this.tip, this.explanation, super.key});

  final CoachTip tip;

  /// Optional plain-language version of the tip. The rule-based
  /// reason and action always stay visible above it.
  final String? explanation;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (tip.kind) {
      CoachTipKind.billCoverage => (
          Icons.receipt_long,
          Colors.orange.shade800,
        ),
      CoachTipKind.rentShare => (Icons.home, Colors.orange.shade800),
      CoachTipKind.emiShare => (Icons.calculate, Colors.orange.shade800),
      CoachTipKind.spendingPace => (
          Icons.trending_up,
          Colors.orange.shade800,
        ),
      CoachTipKind.bufferSurplus => (
          Icons.savings,
          Colors.green.shade700,
        ),
      CoachTipKind.calmDefault => (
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
                Expanded(
                  child: Text(
                    tip.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(tip.reason),
            const SizedBox(height: 8),
            Text('Action: ${tip.action}'),
            if (explanation != null) ...[
              const SizedBox(height: 8),
              Text(
                'In simple words: $explanation',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
