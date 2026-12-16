import 'package:ai_finance_coach/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:ai_finance_coach/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:ai_finance_coach/features/expenses/data/repositories/demo_expense_repository.dart';
import 'package:ai_finance_coach/features/expenses/domain/entities/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Dashboard totals come from the demo data', () async {
    final cubit = DashboardCubit(DemoExpenseRepository());
    await cubit.loadDashboard();

    final state = cubit.state;
    expect(state, isA<DashboardLoaded>());
    final loaded = state as DashboardLoaded;

    expect(loaded.totalBalance, 60650);
    expect(loaded.monthIncome, 65000);
    expect(loaded.monthExpense, 27099);
    expect(loaded.unpaidBillsTotal, 14519);
    expect(loaded.summaryMonth, DateTime(2026, 11));

    expect(loaded.topCategories.first.category, ExpenseCategory.rent);
    expect(loaded.topCategories.first.amount, 12000);
    expect(loaded.topCategories[1].category, ExpenseCategory.groceries);
    expect(loaded.topCategories[1].amount, 6640);

    expect(loaded.recentTransactions.length, 5);
    expect(loaded.recentTransactions.first.title, 'Weekly groceries');
    expect(loaded.recentTransactions.first.amount, 2210);
    expect(loaded.recentTransactions.last.title, 'Weekly groceries');
    expect(loaded.recentTransactions.last.amount, 1980);

    expect(loaded.alertAttentionCount, 2);
    expect(
      loaded.topAlertTitle,
      'Upcoming bills are more than Everyday Spending',
    );

    expect(loaded.paidBills.length, 1);
    expect(loaded.paidBills.first.name, 'Mobile recharge');

    await cubit.close();
  });
}
