import 'package:ai_finance_coach/features/expenses/data/repositories/demo_expense_repository.dart';
import 'package:ai_finance_coach/features/expenses/domain/entities/transaction.dart';
import 'package:ai_finance_coach/features/insights/presentation/cubit/insights_cubit.dart';
import 'package:ai_finance_coach/features/insights/presentation/cubit/insights_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Insights breakdown comes from the demo data', () async {
    final cubit = InsightsCubit(DemoExpenseRepository());
    await cubit.loadInsights();

    final state = cubit.state;
    expect(state, isA<InsightsLoaded>());
    final loaded = state as InsightsLoaded;

    expect(loaded.summaryMonth, DateTime(2026, 11));
    expect(loaded.monthIncome, 65000);
    expect(loaded.monthExpense, 27099);
    expect(loaded.categories.length, 7);

    expect(loaded.categories[0].category, ExpenseCategory.rent);
    expect(loaded.categories[0].amount, 12000);
    expect(loaded.categories[0].transactionCount, 1);
    expect(loaded.categories[0].share, closeTo(0.443, 0.001));

    expect(loaded.categories[1].category, ExpenseCategory.groceries);
    expect(loaded.categories[1].amount, 6640);
    expect(loaded.categories[1].transactionCount, 3);
    expect(loaded.categories[1].share, closeTo(0.245, 0.001));

    expect(loaded.categories[2].category, ExpenseCategory.shopping);
    expect(loaded.categories[2].amount, 2799);
    expect(loaded.categories[3].category, ExpenseCategory.transport);
    expect(loaded.categories[3].amount, 2120);
    expect(loaded.categories[4].category, ExpenseCategory.utilities);
    expect(loaded.categories[4].amount, 1480);
    expect(loaded.categories[5].category, ExpenseCategory.food);
    expect(loaded.categories[5].amount, 1310);
    expect(loaded.categories[6].category, ExpenseCategory.entertainment);
    expect(loaded.categories[6].amount, 750);
    expect(loaded.categories[6].share, closeTo(0.028, 0.001));

    await cubit.close();
  });
}
