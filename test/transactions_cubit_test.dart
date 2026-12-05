import 'package:ai_finance_coach/features/expenses/data/repositories/demo_expense_repository.dart';
import 'package:ai_finance_coach/features/expenses/domain/entities/transaction.dart';
import 'package:ai_finance_coach/features/expenses/presentation/cubit/transactions_cubit.dart';
import 'package:ai_finance_coach/features/expenses/presentation/cubit/transactions_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late TransactionsCubit cubit;

  setUp(() {
    cubit = TransactionsCubit(DemoExpenseRepository());
  });

  tearDown(() => cubit.close());

  test('loads all 12 transactions, newest first', () async {
    await cubit.load();

    expect(cubit.state.status, TransactionsStatus.loaded);
    expect(cubit.state.all.length, 12);
    expect(cubit.state.visible.first.title, 'Weekly groceries');
    expect(cubit.state.visible.first.date, DateTime(2026, 11, 20));
    expect(cubit.state.visible.last.title, 'Salary — November');
    expect(
      cubit.state.summaryLine,
      '12 transactions · ₹65,000 in · ₹27,099 spent',
    );
  });

  test('Groceries filter shows 3 transactions totalling ₹6,640', () async {
    await cubit.load();

    cubit.selectFilter(ExpenseCategory.groceries);

    expect(cubit.state.visible.length, 3);
    expect(cubit.state.summaryLine, '3 transactions · ₹6,640 spent');
  });

  test('Salary filter shows the one income transaction', () async {
    await cubit.load();

    cubit.selectFilter(ExpenseCategory.salary);

    expect(cubit.state.visible.length, 1);
    expect(cubit.state.summaryLine, '1 transaction · ₹65,000 in');
  });

  test('Rent filter shows the single rent payment', () async {
    await cubit.load();

    cubit.selectFilter(ExpenseCategory.rent);

    expect(cubit.state.visible.length, 1);
    expect(cubit.state.summaryLine, '1 transaction · ₹12,000 spent');
  });

  test('filter counts match the demo data', () async {
    await cubit.load();

    expect(cubit.state.countFor(null), 12);
    expect(cubit.state.countFor(ExpenseCategory.salary), 1);
    expect(cubit.state.countFor(ExpenseCategory.rent), 1);
    expect(cubit.state.countFor(ExpenseCategory.groceries), 3);
    expect(cubit.state.countFor(ExpenseCategory.food), 2);
    expect(cubit.state.countFor(ExpenseCategory.transport), 2);
    expect(cubit.state.countFor(ExpenseCategory.utilities), 1);
    expect(cubit.state.countFor(ExpenseCategory.entertainment), 1);
    expect(cubit.state.countFor(ExpenseCategory.shopping), 1);
    expect(cubit.state.countFor(ExpenseCategory.other), 0);
  });
}
