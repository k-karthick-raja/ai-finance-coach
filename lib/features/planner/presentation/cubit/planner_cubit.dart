import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../alerts/domain/services/low_balance_alert_engine.dart';
import '../../../expenses/domain/entities/transaction.dart';
import '../../../expenses/domain/repositories/expense_repository.dart';
import '../../domain/entities/bill_plan.dart';
import '../../domain/services/emi_calculator.dart';
import 'planner_state.dart';

/// Loads the demo accounts, transactions and bills for the bill plan,
/// and reruns the EMI maths as the sliders move, so the screen only
/// renders state.
class PlannerCubit extends Cubit<PlannerState> {
  PlannerCubit(this._repository) : super(const PlannerLoading());

  final ExpenseRepository _repository;
  final _emiCalculator = const EmiCalculator();

  /// Demo monthly salary the EMI is compared against.
  double _monthlySalary = 0;

  Future<void> loadPlanner() async {
    emit(const PlannerLoading());
    try {
      final accounts = await _repository.getAccounts();
      final transactions = await _repository.getTransactions();
      final bills = await _repository.getBills();

      // The plan is based on the latest demo transaction date, so it
      // follows the demo data instead of the calendar.
      final asOf = transactions.isEmpty
          ? DateTime.now()
          : transactions
              .map((transaction) => transaction.date)
              .reduce((a, b) => a.isAfter(b) ? a : b);

      // Same alert engine as the alerts screen, so the bill figures
      // here can never disagree with the alerts.
      final summary = const LowBalanceAlertEngine().evaluate(
        accounts: accounts,
        transactions: transactions,
        bills: bills,
        asOf: asOf,
      );

      final horizon = asOf.add(
        const Duration(days: LowBalanceAlertEngine.billsHorizonDays),
      );
      final upcomingBills = bills
          .where((bill) => !bill.isPaid && !bill.dueDate.isAfter(horizon))
          .toList()
        ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
      final paidBills = bills.where((bill) => bill.isPaid).toList()
        ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

      // The spending account is the lowest-balance current account,
      // the same pick the alert engine makes.
      final currentAccounts =
          accounts.where((account) => account.type == 'Current').toList();
      final spendingAccount = currentAccounts.isEmpty
          ? null
          : currentAccounts.reduce(
              (a, b) => a.balance <= b.balance ? a : b,
            );
      final shortfall = spendingAccount == null ||
              spendingAccount.balance >= summary.upcomingBillsTotal
          ? 0.0
          : summary.upcomingBillsTotal - spendingAccount.balance;

      // The EMI is compared with the latest month's income, the demo
      // monthly salary.
      _monthlySalary = transactions
          .where((transaction) =>
              transaction.type == TransactionType.income &&
              transaction.date.year == asOf.year &&
              transaction.date.month == asOf.month)
          .fold<double>(0, (sum, transaction) => sum + transaction.amount);

      emit(PlannerLoaded(
        emi: _emiCalculator.calculate(
          amount: EmiCalculator.defaultAmount,
          annualRatePercent: EmiCalculator.defaultRatePercent,
          years: EmiCalculator.defaultYears,
          monthlySalary: _monthlySalary,
        ),
        billPlan: BillPlan(
          asOf: asOf,
          upcomingBills: upcomingBills,
          paidBills: paidBills,
          totalDue: summary.upcomingBillsTotal,
          spendingAccountName: spendingAccount?.name,
          spendingBalance: spendingAccount?.balance,
          shortfall: shortfall,
          projectedBalance: summary.projectedBalance,
        ),
      ));
    } on Object catch (_) {
      emit(const PlannerError('Could not load the planner.'));
    }
  }

  /// Reruns the EMI maths for new slider values. The bill plan is
  /// unchanged, so nothing is reloaded.
  void updateEmi({
    required double amount,
    required double annualRatePercent,
    required int years,
  }) {
    final current = state;
    if (current is! PlannerLoaded) {
      return;
    }
    emit(PlannerLoaded(
      emi: _emiCalculator.calculate(
        amount: amount,
        annualRatePercent: annualRatePercent,
        years: years,
        monthlySalary: _monthlySalary,
      ),
      billPlan: current.billPlan,
    ));
  }
}
