/// Which coach rule a tip came from.
enum CoachTipKind {
  billCoverage,
  rentShare,
  emiShare,
  spendingPace,
  bufferSurplus,
  calmDefault,
}

/// One rule-based coach tip, with the figures behind it.
///
/// Every tip has a title, a one-line reason using the exact calculated
/// figure, and one clear action. The text is plain language so the
/// screen only renders it. Nothing here is real money — the rules run
/// on demo data.
class CoachTip {
  const CoachTip({
    required this.kind,
    required this.title,
    required this.reason,
    required this.action,
  });

  /// The rule that produced this tip.
  final CoachTipKind kind;

  /// Short headline, e.g. `Keep money aside for upcoming bills`.
  final String title;

  /// One line with the exact calculated figure behind the tip.
  final String reason;

  /// The one clear action to take.
  final String action;
}

/// The coach tips for one snapshot of the data, most urgent first.
class CoachTipsSummary {
  const CoachTipsSummary({
    required this.asOf,
    required this.tips,
  });

  /// Date the tips are based on (the latest demo transaction date).
  final DateTime asOf;

  /// At most three tips, ordered by urgency.
  final List<CoachTip> tips;
}
