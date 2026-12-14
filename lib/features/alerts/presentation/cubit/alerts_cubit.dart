import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../expenses/domain/repositories/expense_repository.dart';
import '../../domain/services/low_balance_alert_engine.dart';
import 'alerts_state.dart';

/// Loads the demo accounts, transactions and bills and runs the
/// low-balance checks, so the screen only renders state.
class AlertsCubit extends Cubit<AlertsState> {
  AlertsCubit(this._repository) : super(const AlertsLoading());

  final ExpenseRepository _repository;

  Future<void> loadAlerts() async {
    emit(const AlertsLoading());
    try {
      final accounts = await _repository.getAccounts();
      final transactions = await _repository.getTransactions();
      final bills = await _repository.getBills();

      // The checks are based on the latest demo transaction date, so
      // they follow the demo data instead of the calendar.
      final asOf = transactions.isEmpty
          ? DateTime.now()
          : transactions
              .map((transaction) => transaction.date)
              .reduce((a, b) => a.isAfter(b) ? a : b);

      final summary = const LowBalanceAlertEngine().evaluate(
        accounts: accounts,
        transactions: transactions,
        bills: bills,
        asOf: asOf,
      );

      emit(AlertsLoaded(summary: summary));
    } on Object catch (_) {
      emit(const AlertsError('Could not load low-balance alerts.'));
    }
  }
}
