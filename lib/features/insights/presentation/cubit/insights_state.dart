import '../../../expenses/domain/entities/transaction.dart';

/// Spending for one category in the insights month.
class CategoryBreakdown {
  const CategoryBreakdown({
    required this.category,
    required this.transactionCount,
    required this.amount,
    required this.share,
  });

  final ExpenseCategory category;

  /// How many transactions the category has in the month.
  final int transactionCount;

  /// Total spent on the category in the month.
  final double amount;

  /// Share of the month's spending, from 0 to 1.
  final double share;
}

/// States for the spending insights screen.
abstract class InsightsState {
  const InsightsState();
}

/// Still reading the demo data.
class InsightsLoading extends InsightsState {
  const InsightsLoading();
}

/// Demo data loaded, breakdown already worked out.
class InsightsLoaded extends InsightsState {
  const InsightsLoaded({
    required this.summaryMonth,
    required this.monthIncome,
    required this.monthExpense,
    required this.categories,
  });

  /// Year and month the breakdown covers (the latest month in the
  /// demo transactions).
  final DateTime summaryMonth;

  /// Money in during [summaryMonth].
  final double monthIncome;

  /// Money out during [summaryMonth].
  final double monthExpense;

  /// Spending by category in [summaryMonth], biggest first.
  final List<CategoryBreakdown> categories;
}

/// The demo data could not be read.
class InsightsError extends InsightsState {
  const InsightsError(this.message);

  final String message;
}
