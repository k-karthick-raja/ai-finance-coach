import '../../domain/entities/coach_tip.dart';

/// States for the coach tips screen.
abstract class CoachState {
  const CoachState();
}

/// Still reading the demo data.
class CoachLoading extends CoachState {
  const CoachLoading();
}

/// Demo data loaded, tips already worked out.
class CoachLoaded extends CoachState {
  const CoachLoaded({required this.summary, this.explanations = const []});

  /// The coach tips, most urgent first.
  final CoachTipsSummary summary;

  /// Plain-language explanation per tip, same order as the tips.
  /// Null (or missing) means the rule-based text stands on its own.
  final List<String?> explanations;
}

/// The demo data could not be read.
class CoachError extends CoachState {
  const CoachError(this.message);

  final String message;
}
