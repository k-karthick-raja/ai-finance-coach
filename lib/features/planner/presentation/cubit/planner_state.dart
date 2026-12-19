import '../../domain/entities/bill_plan.dart';
import '../../domain/entities/emi_result.dart';

/// States for the EMI & bill planner screen.
abstract class PlannerState {
  const PlannerState();
}

/// Still reading the demo data.
class PlannerLoading extends PlannerState {
  const PlannerLoading();
}

/// Demo data loaded, EMI and bill plan already worked out.
class PlannerLoaded extends PlannerState {
  const PlannerLoaded({required this.emi, required this.billPlan});

  /// The current EMI calculation.
  final EmiResult emi;

  /// Upcoming bills and the coverage check.
  final BillPlan billPlan;
}

/// The demo data could not be read.
class PlannerError extends PlannerState {
  const PlannerError(this.message);

  final String message;
}
