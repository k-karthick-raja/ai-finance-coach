import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../expenses/domain/entities/transaction.dart';
import '../../../expenses/domain/repositories/expense_repository.dart';
import 'insights_state.dart';

/// Loads the transactions and works out the spending breakdown for the
/// latest month, so the screen only renders state.
class InsightsCubit extends Cubit<InsightsState> {
  InsightsCubit(this._repository) : super(const InsightsLoading());

  final ExpenseRepository _repository;

  Future<void> loadInsights() async {
    emit(const InsightsLoading());
    try {
      final transactions = await _repository.getTransactions();

      // The breakdown covers the latest month present in the
      // transactions, so it follows the demo data instead of the
      // calendar — the same month the dashboard summarises.
      final latestDate = transactions.isEmpty
          ? DateTime.now()
          : transactions
              .map((transaction) => transaction.date)
              .reduce((a, b) => a.isAfter(b) ? a : b);
      final monthTransactions = transactions
          .where((transaction) =>
              transaction.date.year == latestDate.year &&
              transaction.date.month == latestDate.month)
          .toList();
      final monthIncome = monthTransactions
          .where((transaction) => transaction.type == TransactionType.income)
          .fold<double>(0, (sum, transaction) => sum + transaction.amount);
      final monthExpense = monthTransactions
          .where((transaction) => transaction.type == TransactionType.expense)
          .fold<double>(0, (sum, transaction) => sum + transaction.amount);

      final byCategory = <ExpenseCategory, _CategoryTotals>{};
      for (final transaction in monthTransactions) {
        if (transaction.type != TransactionType.expense) {
          continue;
        }
        byCategory.update(
          transaction.category,
          (totals) => _CategoryTotals(
            count: totals.count + 1,
            amount: totals.amount + transaction.amount,
          ),
          ifAbsent: () =>
              _CategoryTotals(count: 1, amount: transaction.amount),
        );
      }
      final categories = byCategory.entries
          .map(
            (entry) => CategoryBreakdown(
              category: entry.key,
              transactionCount: entry.value.count,
              amount: entry.value.amount,
              share: monthExpense == 0
                  ? 0
                  : entry.value.amount / monthExpense,
            ),
          )
          .toList()
        ..sort((a, b) => b.amount.compareTo(a.amount));

      emit(InsightsLoaded(
        summaryMonth: DateTime(latestDate.year, latestDate.month),
        monthIncome: monthIncome,
        monthExpense: monthExpense,
        categories: categories,
      ));
    } on Object catch (_) {
      emit(const InsightsError('Could not load spending insights.'));
    }
  }
}

/// Running count and total for one category, while the breakdown is built.
class _CategoryTotals {
  const _CategoryTotals({required this.count, required this.amount});

  final int count;
  final double amount;
}
