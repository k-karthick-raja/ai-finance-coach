import '../../domain/entities/transaction.dart';
import '../transactions_format.dart';

enum TransactionsStatus { loading, loaded, error }

/// State for the transactions list.
///
/// [all] holds every transaction, newest first. [selectedCategory] is the
/// active filter chip, or null for "All". Everything the screen shows —
/// the visible rows, the per-chip counts and the summary line — is derived
/// from these two, so the screen can never disagree with the data.
class TransactionsState {
  const TransactionsState({
    this.status = TransactionsStatus.loading,
    this.all = const [],
    this.selectedCategory,
  });

  final TransactionsStatus status;
  final List<Transaction> all;
  final ExpenseCategory? selectedCategory;

  /// Transactions matching the active filter, newest first.
  List<Transaction> get visible {
    if (selectedCategory == null) {
      return all;
    }
    return all.where((t) => t.category == selectedCategory).toList();
  }

  /// How many transactions a filter chip stands for.
  int countFor(ExpenseCategory? category) {
    if (category == null) {
      return all.length;
    }
    return all.where((t) => t.category == category).length;
  }

  double get _filteredIncome => visible
      .where((t) => t.type == TransactionType.income)
      .fold(0, (sum, t) => sum + t.amount);

  double get _filteredSpent => visible
      .where((t) => t.type == TransactionType.expense)
      .fold(0, (sum, t) => sum + t.amount);

  /// One line above the list, e.g. "12 transactions · ₹65,000 in ·
  /// ₹27,099 spent" for All, "3 transactions · ₹6,640 spent" for
  /// Groceries, "1 transaction · ₹65,000 in" for Salary.
  String get summaryLine {
    final count = visible.length;
    final noun = count == 1 ? 'transaction' : 'transactions';
    final parts = <String>['$count $noun'];
    if (_filteredIncome > 0) {
      parts.add('${formatRupees(_filteredIncome)} in');
    }
    if (_filteredSpent > 0) {
      parts.add('${formatRupees(_filteredSpent)} spent');
    }
    return parts.join(' · ');
  }

  TransactionsState copyWith({
    TransactionsStatus? status,
    List<Transaction>? all,
    ExpenseCategory? selectedCategory,
    bool clearFilter = false,
  }) {
    return TransactionsState(
      status: status ?? this.status,
      all: all ?? this.all,
      selectedCategory:
          clearFilter ? null : selectedCategory ?? this.selectedCategory,
    );
  }
}
