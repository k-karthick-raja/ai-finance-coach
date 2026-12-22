import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../alerts/domain/services/low_balance_alert_engine.dart';
import '../../../coach/domain/services/coach_tip_engine.dart';
import '../../../planner/domain/services/emi_calculator.dart';
import '../../../expenses/domain/entities/transaction.dart';
import '../../../expenses/domain/repositories/expense_repository.dart';
import 'dashboard_state.dart';

/// Loads the demo accounts, transactions and bills and works out the
/// dashboard totals, so the screen only renders state.
class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._repository) : super(const DashboardLoading());

  final ExpenseRepository _repository;

  Future<void> loadDashboard() async {
    emit(const DashboardLoading());
    try {
      final accounts = await _repository.getAccounts();
      final transactions = await _repository.getTransactions();
      final bills = await _repository.getBills();

      final totalBalance =
          accounts.fold<double>(0, (sum, account) => sum + account.balance);

      // The summary covers the latest month present in the transactions,
      // so it follows the demo data instead of the calendar.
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

      final byCategory = <ExpenseCategory, double>{};
      for (final transaction in monthTransactions) {
        if (transaction.type != TransactionType.expense) {
          continue;
        }
        byCategory.update(
          transaction.category,
          (amount) => amount + transaction.amount,
          ifAbsent: () => transaction.amount,
        );
      }
      final topCategories = byCategory.entries
          .map((entry) =>
              CategorySpending(category: entry.key, amount: entry.value))
          .toList()
        ..sort((a, b) => b.amount.compareTo(a.amount));

      final recentTransactions = [...transactions]
        ..sort((a, b) => b.date.compareTo(a.date));

      final unpaidBills = bills.where((bill) => !bill.isPaid).toList()
        ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
      final paidBills = bills.where((bill) => bill.isPaid).toList()
        ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

      // Same alert engine as the alerts screen, run on the data
      // already loaded here, so the counts cannot disagree.
      final alertSummary = const LowBalanceAlertEngine().evaluate(
        accounts: accounts,
        transactions: transactions,
        bills: bills,
        asOf: latestDate,
      );

      // Same coach rules as the coach screen, run on the data
      // already loaded here, so the tip cannot disagree. The EMI
      // rule checks the planner's example loan, as on that screen.
      final exampleEmi = const EmiCalculator().calculate(
        amount: EmiCalculator.defaultAmount,
        annualRatePercent: EmiCalculator.defaultRatePercent,
        years: EmiCalculator.defaultYears,
        monthlySalary: monthIncome,
      );
      final coachSummary = const CoachTipEngine().evaluate(
        accounts: accounts,
        transactions: transactions,
        bills: bills,
        asOf: latestDate,
        plannedMonthlyEmi: exampleEmi.monthlyEmi,
      );

      // Last due date among the bills the alert checks count as
      // upcoming, for the planner card.
      final horizon = latestDate
          .add(const Duration(days: LowBalanceAlertEngine.billsHorizonDays));
      final upcomingBills = unpaidBills
          .where((bill) => !bill.dueDate.isAfter(horizon))
          .toList();

      emit(DashboardLoaded(
        accounts: accounts,
        totalBalance: totalBalance,
        summaryMonth: DateTime(latestDate.year, latestDate.month),
        monthIncome: monthIncome,
        monthExpense: monthExpense,
        topCategories: topCategories,
        unpaidBills: unpaidBills,
        unpaidBillsTotal: unpaidBills.fold<double>(
          0,
          (sum, bill) => sum + bill.amount,
        ),
        paidBills: paidBills,
        recentTransactions: recentTransactions.take(5).toList(),
        alertAttentionCount: alertSummary.attentionCount,
        topAlertTitle: alertSummary.topAlert?.title ?? '',
        plannerBillsDueTotal: alertSummary.upcomingBillsTotal,
        plannerLastDueDate:
            upcomingBills.isEmpty ? null : upcomingBills.last.dueDate,
        coachTipCount: coachSummary.tips.length,
        topCoachTipTitle: coachSummary.tips.first.title,
      ));
    } on Object catch (_) {
      emit(const DashboardError('Could not load the dashboard.'));
    }
  }
}
