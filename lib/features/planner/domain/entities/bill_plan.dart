import '../../../expenses/domain/entities/bill.dart';

/// Upcoming bills and whether the spending account can cover them.
///
/// The totals come from the same low-balance checks behind the alerts
/// screen, so the planner and alerts always agree. Demo data only.
class BillPlan {
  const BillPlan({
    required this.asOf,
    required this.upcomingBills,
    required this.paidBills,
    required this.totalDue,
    required this.spendingAccountName,
    required this.spendingBalance,
    required this.shortfall,
    required this.projectedBalance,
  });

  /// Date the plan is based on (the latest demo transaction date).
  final DateTime asOf;

  /// Unpaid bills due within the horizon, soonest first.
  final List<Bill> upcomingBills;

  /// Bills already paid, soonest due first.
  final List<Bill> paidBills;

  /// Sum of [upcomingBills].
  final double totalDue;

  /// Name of the spending account, when the demo data has one.
  final String? spendingAccountName;

  /// Balance of the spending account, when the demo data has one.
  final double? spendingBalance;

  /// How much [totalDue] is above the spending balance, or zero.
  final double shortfall;

  /// Total balance after the upcoming bills are paid.
  final double projectedBalance;
}
