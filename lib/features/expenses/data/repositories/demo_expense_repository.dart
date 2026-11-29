import '../../domain/entities/account.dart';
import '../../domain/entities/bill.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/expense_repository.dart';
import '../datasources/demo_data_source.dart';

/// [ExpenseRepository] backed by hardcoded demo data.
///
/// No network, no database, no real money. It just hands back what
/// [DemoDataSource] holds, so the dashboard, transactions list and insights
/// screens can build on it in later changes.
class DemoExpenseRepository implements ExpenseRepository {
  DemoExpenseRepository({DemoDataSource? dataSource})
      : _dataSource = dataSource ?? DemoDataSource();

  final DemoDataSource _dataSource;

  @override
  Future<List<Account>> getAccounts() async => _dataSource.accounts;

  @override
  Future<List<Transaction>> getTransactions() async =>
      _dataSource.transactions;

  @override
  Future<List<Bill>> getBills() async => _dataSource.bills;
}
