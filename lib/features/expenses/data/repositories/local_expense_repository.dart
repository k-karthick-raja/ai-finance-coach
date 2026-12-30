import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/account.dart';
import '../../domain/entities/bill.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/expense_repository.dart';
import '../datasources/demo_data_source.dart';

/// [ExpenseRepository] that keeps transactions on the device.
///
/// Sample data is only the seed: on first run it is written to local
/// storage, and from then on the stored list is the source of truth, so
/// entries the user adds or edits survive an app restart.
///
/// Saving follows the same rule as the offline queue work: save the
/// user's intent first, apply it second. A save is written to a pending
/// action queue in local storage before anything else happens, then the
/// queue is processed in order (FIFO) and each action upserts its
/// transaction into the stored list. If the app is closed in between,
/// the queued action is still there on the next launch and is applied
/// before transactions are read, so an entry is never lost.
class LocalExpenseRepository implements ExpenseRepository {
  LocalExpenseRepository({
    DemoDataSource? seed,
    Future<SharedPreferences> Function()? preferences,
  })  : _seed = seed ?? DemoDataSource(),
        _preferences = preferences;

  static const String _transactionsKey = 'transactions_v1';
  static const String _queueKey = 'pending_actions_v1';

  final DemoDataSource _seed;
  final Future<SharedPreferences> Function()? _preferences;

  Future<SharedPreferences> _prefs() {
    final factory = _preferences;
    if (factory != null) {
      return factory();
    }
    return SharedPreferences.getInstance();
  }

  @override
  Future<List<Account>> getAccounts() async => _seed.accounts;

  @override
  Future<List<Bill>> getBills() async => _seed.bills;

  @override
  Future<List<Transaction>> getTransactions() async {
    final prefs = await _prefs();
    await _processQueue(prefs);
    return _readTransactions(prefs);
  }

  @override
  Future<void> saveTransaction(Transaction transaction) async {
    final prefs = await _prefs();
    await _enqueue(prefs, transaction);
    await _processQueue(prefs);
  }

  /// How many saved actions are still waiting to be applied.
  Future<int> pendingActionCount() async {
    final prefs = await _prefs();
    return _readQueue(prefs).length;
  }

  Future<void> _enqueue(
    SharedPreferences prefs,
    Transaction transaction,
  ) async {
    final queue = _readQueue(prefs);
    final action = <String, dynamic>{
      'id':
          'upsert-${transaction.id}-${DateTime.now().microsecondsSinceEpoch}',
      'type': 'upsert_transaction',
      'payload': transaction.toJson(),
    };
    // A repeated action id is a retry of the same intent, not a new one.
    if (queue.any((queued) => queued['id'] == action['id'])) {
      return;
    }
    queue.add(action);
    await prefs.setString(_queueKey, jsonEncode(queue));
  }

  Future<void> _processQueue(SharedPreferences prefs) async {
    final queue = _readQueue(prefs);
    if (queue.isEmpty) {
      return;
    }
    final transactions = _readTransactions(prefs);
    for (final action in queue) {
      if (action['type'] != 'upsert_transaction') {
        continue;
      }
      final transaction = Transaction.fromJson(
        Map<String, dynamic>.from(action['payload'] as Map),
      );
      final index = transactions.indexWhere((t) => t.id == transaction.id);
      if (index == -1) {
        transactions.add(transaction);
      } else {
        transactions[index] = transaction;
      }
    }
    await _writeTransactions(prefs, transactions);
    await prefs.remove(_queueKey);
  }

  List<Transaction> _readTransactions(SharedPreferences prefs) {
    final stored = prefs.getString(_transactionsKey);
    if (stored == null) {
      return List.of(_seed.transactions);
    }
    try {
      final decoded = jsonDecode(stored) as List<dynamic>;
      return decoded
          .map(
            (item) =>
                Transaction.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
    } catch (_) {
      // Stored data we cannot read should not take the app down with it.
      return List.of(_seed.transactions);
    }
  }

  Future<void> _writeTransactions(
    SharedPreferences prefs,
    List<Transaction> transactions,
  ) {
    return prefs.setString(
      _transactionsKey,
      jsonEncode(transactions.map((t) => t.toJson()).toList()),
    );
  }

  List<Map<String, dynamic>> _readQueue(SharedPreferences prefs) {
    final stored = prefs.getString(_queueKey);
    if (stored == null) {
      return [];
    }
    try {
      final decoded = jsonDecode(stored) as List<dynamic>;
      return decoded
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    } catch (_) {
      return [];
    }
  }
}
