import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../expenses/domain/entities/transaction.dart';
import '../../../expenses/domain/repositories/expense_repository.dart';
import '../../../planner/domain/services/emi_calculator.dart';
import '../../domain/services/coach_tip_engine.dart';
import '../../domain/services/tip_explainer.dart';
import 'coach_state.dart';

/// Loads the demo accounts, transactions and bills and runs the coach
/// rules, so the screen only renders state.
class CoachCubit extends Cubit<CoachState> {
  CoachCubit(this._repository, {TipExplainer? explainer})
      : _explainer = explainer ?? const RuleOnlyExplainer(),
        super(const CoachLoading());

  final ExpenseRepository _repository;
  final TipExplainer _explainer;

  Future<void> loadTips() async {
    emit(const CoachLoading());
    try {
      final accounts = await _repository.getAccounts();
      final transactions = await _repository.getTransactions();
      final bills = await _repository.getBills();

      // The tips are based on the latest demo transaction date, so
      // they follow the demo data instead of the calendar.
      final asOf = transactions.isEmpty
          ? DateTime.now()
          : transactions
              .map((transaction) => transaction.date)
              .reduce((a, b) => a.isAfter(b) ? a : b);

      // The EMI rule checks the planner's example loan against the
      // latest month's income, the same figures the planner screen
      // opens with.
      final monthIncome = transactions
          .where(
            (transaction) =>
                transaction.type == TransactionType.income &&
                transaction.date.year == asOf.year &&
                transaction.date.month == asOf.month,
          )
          .fold<double>(0, (sum, transaction) => sum + transaction.amount);
      final exampleEmi = const EmiCalculator().calculate(
        amount: EmiCalculator.defaultAmount,
        annualRatePercent: EmiCalculator.defaultRatePercent,
        years: EmiCalculator.defaultYears,
        monthlySalary: monthIncome,
      );

      final summary = const CoachTipEngine().evaluate(
        accounts: accounts,
        transactions: transactions,
        bills: bills,
        asOf: asOf,
        plannedMonthlyEmi: exampleEmi.monthlyEmi,
      );

      emit(CoachLoaded(summary: summary));

      // AI explains, code calculates: explanations arrive after the
      // rule-based tips are already on screen, and any failure simply
      // leaves the rule text as it is.
      final explanations = await Future.wait(
        summary.tips.map(_explainer.explain),
      );
      if (explanations.any((text) => text != null) && !isClosed) {
        emit(CoachLoaded(summary: summary, explanations: explanations));
      }
    } on Object catch (_) {
      emit(const CoachError('Could not load coach tips.'));
    }
  }
}
