import '../entities/coach_tip.dart';

/// Explains one coach tip in plain language.
///
/// The rule engine does all the maths. An explainer only rewords a tip
/// that already exists — it never invents figures or new advice.
/// Returning null means "no explanation", and the screen falls back to
/// the rule-based text, so the app works fully without AI.
abstract class TipExplainer {
  Future<String?> explain(CoachTip tip);
}

/// No AI: always fall back to the rule-based text.
class RuleOnlyExplainer implements TipExplainer {
  const RuleOnlyExplainer();

  @override
  Future<String?> explain(CoachTip tip) async => null;
}
