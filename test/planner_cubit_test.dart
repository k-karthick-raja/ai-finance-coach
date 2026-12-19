import 'package:ai_finance_coach/features/expenses/data/repositories/demo_expense_repository.dart';
import 'package:ai_finance_coach/features/planner/presentation/cubit/planner_cubit.dart';
import 'package:ai_finance_coach/features/planner/presentation/cubit/planner_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bill plan and default EMI come from the demo data', () async {
    final cubit = PlannerCubit(DemoExpenseRepository());
    await cubit.loadPlanner();

    final state = cubit.state;
    expect(state, isA<PlannerLoaded>());
    final loaded = state as PlannerLoaded;

    expect(loaded.billPlan.asOf, DateTime(2026, 11, 20));
    expect(loaded.billPlan.totalDue, 14519);
    expect(loaded.billPlan.upcomingBills.length, 3);
    expect(loaded.billPlan.upcomingBills.first.name, 'House rent — December');
    expect(loaded.billPlan.paidBills.length, 1);
    expect(loaded.billPlan.spendingAccountName, 'Everyday Spending');
    expect(loaded.billPlan.spendingBalance, 12400);
    expect(loaded.billPlan.shortfall, 2119);
    expect(loaded.billPlan.projectedBalance, 46131);

    expect(loaded.emi.monthlyEmi.round(), 10871);
    expect(loaded.emi.exceedsSalaryGuardrail, isFalse);

    await cubit.close();
  });

  test('moving the inputs recomputes the EMI and flags the guardrail',
      () async {
    final cubit = PlannerCubit(DemoExpenseRepository());
    await cubit.loadPlanner();

    cubit.updateEmi(amount: 2500000, annualRatePercent: 20, years: 15);

    final loaded = cubit.state as PlannerLoaded;
    expect(loaded.emi.monthlyEmi.round(), 43907);
    expect(loaded.emi.exceedsSalaryGuardrail, isTrue);
    expect(loaded.billPlan.totalDue, 14519);

    await cubit.close();
  });
}
