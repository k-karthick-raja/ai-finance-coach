/// Money in or out, for demo data only.
enum TransactionType { income, expense }

/// Spending category for a transaction.
enum ExpenseCategory {
  groceries,
  food,
  transport,
  rent,
  utilities,
  entertainment,
  shopping,
  salary,
  other,
}

/// A single transaction on demo data.
///
/// Amounts are in rupees. Income is money coming in (salary), expense is
/// money going out. Nothing here comes from a real bank account.
class Transaction {
  const Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.type,
    required this.category,
  });

  /// Stable id, e.g. `txn-001`.
  final String id;

  /// Short label, e.g. `Weekly groceries`.
  final String title;

  /// Amount in rupees, always positive. [type] says in or out.
  final double amount;

  /// Date the transaction happened.
  final DateTime date;

  /// Income or expense.
  final TransactionType type;

  /// What the money was for.
  final ExpenseCategory category;
}
