import '../entities/account.dart';
import '../entities/bill.dart';
import '../entities/transaction.dart';

/// Reads accounts, transactions and bills.
///
/// The app only has a demo implementation of this for now. A real data
/// source can replace it later behind the same interface, without the UI
/// needing to change.
abstract class ExpenseRepository {
  Future<List<Account>> getAccounts();

  Future<List<Transaction>> getTransactions();

  Future<List<Bill>> getBills();
}
