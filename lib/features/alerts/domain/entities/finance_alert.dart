/// Which low-balance check an alert came from.
enum FinanceAlertKind {
  billCoverage,
  spendingBuffer,
  spendingPace,
  projectedBalance,
}

/// How much attention an alert needs, most serious first.
enum FinanceAlertSeverity { critical, warning, watch, onTrack }

/// One low-balance check result, with the figures behind it.
///
/// The message, action and explanation are plain language so the screen
/// only renders them. Nothing here is real money — the checks run on
/// demo data.
class FinanceAlert {
  const FinanceAlert({
    required this.kind,
    required this.severity,
    required this.title,
    required this.message,
    required this.action,
    required this.explanation,
  });

  /// The check that produced this alert.
  final FinanceAlertKind kind;

  /// How serious the result is.
  final FinanceAlertSeverity severity;

  /// Short headline, e.g. `Upcoming bills are more than Everyday Spending`.
  final String title;

  /// One or two lines with the exact figures.
  final String message;

  /// What to do about it, or that no action is needed.
  final String action;

  /// The rule behind the result, so every alert is explainable.
  final String explanation;

  /// True when this alert needs attention rather than being on track.
  bool get needsAttention => severity != FinanceAlertSeverity.onTrack;
}

/// The full set of low-balance checks for one snapshot of the data.
class FinanceAlertSummary {
  const FinanceAlertSummary({
    required this.asOf,
    required this.totalBalance,
    required this.upcomingBillsTotal,
    required this.projectedBalance,
    required this.attentionCount,
    required this.alerts,
  });

  /// Date the checks are based on (the latest demo transaction date).
  final DateTime asOf;

  /// Sum of every account balance.
  final double totalBalance;

  /// Unpaid bills due within the horizon, overdue ones included.
  final double upcomingBillsTotal;

  /// [totalBalance] after the upcoming bills are paid.
  final double projectedBalance;

  /// How many alerts need attention.
  final int attentionCount;

  /// Every check result, most serious first.
  final List<FinanceAlert> alerts;

  /// The most serious alert that needs attention, if any.
  FinanceAlert? get topAlert {
    for (final alert in alerts) {
      if (alert.needsAttention) {
        return alert;
      }
    }
    return null;
  }
}
