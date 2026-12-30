import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/transaction.dart';
import '../../domain/repositories/expense_repository.dart';
import 'transactions_state.dart';

/// Loads the transactions and holds the active category filter.
///
/// The list is sorted newest first once, at load time, so the screen and
/// the tests always see the same order.
class TransactionsCubit extends Cubit<TransactionsState> {
  TransactionsCubit(this._repository) : super(const TransactionsState());

  final ExpenseRepository _repository;

  Future<void> load() async {
    try {
      final transactions = List.of(await _repository.getTransactions())
        ..sort((a, b) => b.date.compareTo(a.date));
      emit(
        TransactionsState(
          status: TransactionsStatus.loaded,
          all: transactions,
        ),
      );
    } catch (_) {
      emit(const TransactionsState(status: TransactionsStatus.error));
    }
  }

  /// Adds a transaction, or saves an edit to an existing one, then
  /// reloads the list keeping the active filter.
  Future<void> save(Transaction transaction) async {
    final filter = state.selectedCategory;
    await _repository.saveTransaction(transaction);
    await load();
    if (filter != null) {
      selectFilter(filter);
    }
  }

  /// Switch the filter chip. Null means "All".
  void selectFilter(ExpenseCategory? category) {
    if (state.status != TransactionsStatus.loaded) {
      return;
    }
    emit(state.copyWith(selectedCategory: category, clearFilter: category == null));
  }
}
