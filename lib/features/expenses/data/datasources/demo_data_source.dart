import '../../domain/entities/account.dart';
import '../../domain/entities/bill.dart';
import '../../domain/entities/transaction.dart';

/// Hardcoded demo data: two accounts, November spending and December bills.
///
/// Everything here is made up. No real money, bank account or bill is
/// involved, and nothing is fetched from the network. Later features read
/// from this source through the demo repository.
class DemoDataSource {
  /// Two sample accounts.
  List<Account> get accounts => const [
        Account(
          id: 'main-savings',
          name: 'Main Savings',
          type: 'Savings',
          balance: 48250,
        ),
        Account(
          id: 'everyday',
          name: 'Everyday Spending',
          type: 'Current',
          balance: 12400,
        ),
      ];

  /// November 2026 spending, plus the month's salary.
  List<Transaction> get transactions => [
        Transaction(
          id: 'txn-001',
          title: 'Salary — November',
          amount: 65000,
          date: DateTime(2026, 11, 1),
          type: TransactionType.income,
          category: ExpenseCategory.salary,
        ),
        Transaction(
          id: 'txn-002',
          title: 'House rent',
          amount: 12000,
          date: DateTime(2026, 11, 2),
          type: TransactionType.expense,
          category: ExpenseCategory.rent,
        ),
        Transaction(
          id: 'txn-003',
          title: 'Weekly groceries',
          amount: 2450,
          date: DateTime(2026, 11, 3),
          type: TransactionType.expense,
          category: ExpenseCategory.groceries,
        ),
        Transaction(
          id: 'txn-004',
          title: 'Metro + bus',
          amount: 620,
          date: DateTime(2026, 11, 4),
          type: TransactionType.expense,
          category: ExpenseCategory.transport,
        ),
        Transaction(
          id: 'txn-005',
          title: 'Lunch with friends',
          amount: 890,
          date: DateTime(2026, 11, 7),
          type: TransactionType.expense,
          category: ExpenseCategory.food,
        ),
        Transaction(
          id: 'txn-006',
          title: 'Electricity bill',
          amount: 1480,
          date: DateTime(2026, 11, 8),
          type: TransactionType.expense,
          category: ExpenseCategory.utilities,
        ),
        Transaction(
          id: 'txn-007',
          title: 'Movie night',
          amount: 750,
          date: DateTime(2026, 11, 10),
          type: TransactionType.expense,
          category: ExpenseCategory.entertainment,
        ),
        Transaction(
          id: 'txn-008',
          title: 'Weekly groceries',
          amount: 1980,
          date: DateTime(2026, 11, 11),
          type: TransactionType.expense,
          category: ExpenseCategory.groceries,
        ),
        Transaction(
          id: 'txn-009',
          title: 'Shoes',
          amount: 2799,
          date: DateTime(2026, 11, 14),
          type: TransactionType.expense,
          category: ExpenseCategory.shopping,
        ),
        Transaction(
          id: 'txn-010',
          title: 'Coffee + snacks',
          amount: 420,
          date: DateTime(2026, 11, 16),
          type: TransactionType.expense,
          category: ExpenseCategory.food,
        ),
        Transaction(
          id: 'txn-011',
          title: 'Fuel',
          amount: 1500,
          date: DateTime(2026, 11, 18),
          type: TransactionType.expense,
          category: ExpenseCategory.transport,
        ),
        Transaction(
          id: 'txn-012',
          title: 'Weekly groceries',
          amount: 2210,
          date: DateTime(2026, 11, 20),
          type: TransactionType.expense,
          category: ExpenseCategory.groceries,
        ),
      ];

  /// December bills, one already paid.
  List<Bill> get bills => [
        Bill(
          id: 'bill-rent-dec',
          name: 'House rent — December',
          amount: 12000,
          dueDate: DateTime(2026, 12, 2),
          isPaid: false,
        ),
        Bill(
          id: 'bill-electricity-dec',
          name: 'Electricity — December',
          amount: 1520,
          dueDate: DateTime(2026, 12, 5),
          isPaid: false,
        ),
        Bill(
          id: 'bill-internet-dec',
          name: 'Broadband',
          amount: 999,
          dueDate: DateTime(2026, 12, 8),
          isPaid: false,
        ),
        Bill(
          id: 'bill-phone-nov',
          name: 'Mobile recharge',
          amount: 299,
          dueDate: DateTime(2026, 11, 25),
          isPaid: true,
        ),
      ];
}
