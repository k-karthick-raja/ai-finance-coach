import '../../../expenses/domain/entities/account.dart';
import '../../../expenses/domain/entities/bill.dart';
import '../../../expenses/domain/entities/transaction.dart';

/// Spending for one category in the summary month.
class CategorySpending {
  const CategorySpending({required this.category, required this.amount});

  final ExpenseCategory category;
  final double amount;
}

/// States for the home dashboard.
abstract class DashboardState {
  const DashboardState();
}

/// Still reading the demo data.
class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

/// Demo data loaded, totals already worked out.
class DashboardLoaded extends DashboardState {
  const DashboardLoaded({
    required this.accounts,
    required this.totalBalance,
    required this.summaryMonth,
    required this.monthIncome,
    required this.monthExpense,
    required this.topCategories,
    required this.unpaidBills,
    required this.unpaidBillsTotal,
    required this.paidBills,
    required this.recentTransactions,
    required this.alertAttentionCount,
    required this.topAlertTitle,
    required this.plannerBillsDueTotal,
    required this.plannerLastDueDate,
    required this.coachTipCount,
    required this.topCoachTipTitle,
  });

  /// The demo accounts.
  final List<Account> accounts;

  /// Sum of every account balance.
  final double totalBalance;

  /// Year and month the spending summary covers (the latest month in the
  /// demo transactions).
  final DateTime summaryMonth;

  /// Money in during [summaryMonth].
  final double monthIncome;

  /// Money out during [summaryMonth].
  final double monthExpense;

  /// Spending by category in [summaryMonth], biggest first.
  final List<CategorySpending> topCategories;

  /// Bills not yet paid, soonest due first.
  final List<Bill> unpaidBills;

  /// Sum of [unpaidBills].
  final double unpaidBillsTotal;

  /// Bills already paid.
  final List<Bill> paidBills;

  /// Latest transactions, newest first.
  final List<Transaction> recentTransactions;

  /// How many low-balance checks need attention.
  final int alertAttentionCount;

  /// Headline of the most serious low-balance alert, when one needs
  /// attention.
  final String topAlertTitle;

  /// Unpaid bills due within the horizon, from the alert checks, for
  /// the planner card.
  final double plannerBillsDueTotal;

  /// Due date of the last upcoming bill, when there is one.
  final DateTime? plannerLastDueDate;

  /// How many coach tips there are right now.
  final int coachTipCount;

  /// Headline of the most urgent coach tip.
  final String topCoachTipTitle;
}

/// The demo data could not be read.
class DashboardError extends DashboardState {
  const DashboardError(this.message);

  final String message;
}
