import 'package:ai_finance_coach/features/expenses/data/repositories/demo_expense_repository.dart';
import 'package:ai_finance_coach/features/expenses/domain/entities/transaction.dart';
import 'package:ai_finance_coach/features/expenses/presentation/cubit/transactions_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late TransactionsCubit cubit;

  setUp(() {
    cubit = TransactionsCubit(DemoExpenseRepository());
  });

  tearDown(() => cubit.close());

  test('saving a new transaction puts it at the top of the list', () async {
    await cubit.load();

    await cubit.save(
      Transaction(
        id: 'txn-user-1',
        title: 'Filter coffee',
        amount: 60,
        date: DateTime(2026, 12, 30),
        type: TransactionType.expense,
        category: ExpenseCategory.food,
      ),
    );

    expect(cubit.state.all.length, 13);
    expect(cubit.state.visible.first.title, 'Filter coffee');
    expect(cubit.state.countFor(ExpenseCategory.food), 3);
  });

  test('saving an edit updates the row and keeps the filter', () async {
    await cubit.load();
    cubit.selectFilter(ExpenseCategory.groceries);

    final groceries = cubit.state.visible.first;
    await cubit.save(groceries.copyWith(amount: 2500));

    expect(cubit.state.selectedCategory, ExpenseCategory.groceries);
    expect(cubit.state.all.length, 12);
    final edited =
        cubit.state.all.singleWhere((t) => t.id == groceries.id);
    expect(edited.amount, 2500);
  });
}
