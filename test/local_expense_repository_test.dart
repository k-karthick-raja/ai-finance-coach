import 'dart:convert';

import 'package:ai_finance_coach/features/expenses/data/repositories/local_expense_repository.dart';
import 'package:ai_finance_coach/features/expenses/domain/entities/transaction.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Transaction coffee() {
    return Transaction(
      id: 'txn-user-1',
      title: 'Filter coffee',
      amount: 60,
      date: DateTime(2026, 12, 30),
      type: TransactionType.expense,
      category: ExpenseCategory.food,
    );
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('first run falls back to the sample seed', () async {
    final repository = LocalExpenseRepository();

    final transactions = await repository.getTransactions();

    expect(transactions.length, 12);
    expect(await repository.pendingActionCount(), 0);
  });

  test('an added transaction is still there on the next launch', () async {
    await LocalExpenseRepository().saveTransaction(coffee());

    // A fresh repository over the same storage is the next app launch.
    final transactions =
        await LocalExpenseRepository().getTransactions();

    expect(transactions.length, 13);
    final saved = transactions.singleWhere((t) => t.id == 'txn-user-1');
    expect(saved.title, 'Filter coffee');
    expect(saved.amount, 60);
    expect(saved.category, ExpenseCategory.food);
  });

  test('editing replaces the entry instead of adding a copy', () async {
    final repository = LocalExpenseRepository();
    await repository.saveTransaction(coffee());
    await repository.saveTransaction(
      coffee().copyWith(title: 'Filter coffee + bun', amount: 90),
    );

    final transactions = await repository.getTransactions();

    expect(transactions.length, 13);
    final saved = transactions.singleWhere((t) => t.id == 'txn-user-1');
    expect(saved.title, 'Filter coffee + bun');
    expect(saved.amount, 90);
  });

  test('a queued action left by a closed app is applied on read', () async {
    // Simulate the app closing after the intent was saved to the queue
    // but before it was applied to the stored list.
    SharedPreferences.setMockInitialValues({
      'pending_actions_v1': jsonEncode([
        {
          'id': 'upsert-txn-user-1-1',
          'type': 'upsert_transaction',
          'payload': coffee().toJson(),
        },
      ]),
    });

    final repository = LocalExpenseRepository();
    final transactions = await repository.getTransactions();

    expect(transactions.length, 13);
    expect(transactions.any((t) => t.id == 'txn-user-1'), isTrue);
    expect(await repository.pendingActionCount(), 0);
  });

  test('unreadable stored data falls back to the sample seed', () async {
    SharedPreferences.setMockInitialValues({
      'transactions_v1': 'not json',
    });

    final transactions =
        await LocalExpenseRepository().getTransactions();

    expect(transactions.length, 12);
  });
}
