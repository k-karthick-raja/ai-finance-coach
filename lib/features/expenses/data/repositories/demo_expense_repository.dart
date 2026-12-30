import '../../domain/entities/account.dart';
import '../../domain/entities/bill.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/expense_repository.dart';
import '../datasources/demo_data_source.dart';

/// [ExpenseRepository] backed by hardcoded sample data, in memory.
///
/// No network, no database, no real money. Saved transactions live only
/// for the current session here; the local repository is the one the app
/// uses, and it persists them on the device.
class DemoExpenseRepository implements ExpenseRepository {
  DemoExpenseRepository({DemoDataSource? dataSource})
      : _dataSource = dataSource ?? DemoDataSource();

  final DemoDataSource _dataSource;

  late final List<Transaction> _transactions =
      List.of(_dataSource.transactions);

  @override
  Future<List<Account>> getAccounts() async => _dataSource.accounts;

  @override
  Future<List<Transaction>> getTransactions() async =>
      List.of(_transactions);

  @override
  Future<List<Bill>> getBills() async => _dataSource.bills;

  @override
  Future<void> saveTransaction(Transaction transaction) async {
    final index = _transactions.indexWhere((t) => t.id == transaction.id);
    if (index == -1) {
      _transactions.add(transaction);
    } else {
      _transactions[index] = transaction;
    }
  }
}
