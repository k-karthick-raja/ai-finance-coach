import '../entities/account.dart';
import '../entities/bill.dart';
import '../entities/transaction.dart';

/// Reads accounts, transactions and bills, and saves transactions.
///
/// The app ships with sample data as a seed. Once the user adds or edits
/// a transaction, the local implementation keeps it on the device, so
/// their own entries survive an app restart.
abstract class ExpenseRepository {
  Future<List<Account>> getAccounts();

  Future<List<Transaction>> getTransactions();

  Future<List<Bill>> getBills();

  /// Adds a new transaction, or replaces the one with the same id.
  Future<void> saveTransaction(Transaction transaction);
}
