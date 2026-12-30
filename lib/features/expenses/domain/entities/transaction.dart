/// Money in or out.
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

/// A single transaction.
///
/// Amounts are in rupees. Income is money coming in (salary), expense is
/// money going out. Entries the user adds are saved on the device only;
/// nothing here comes from a real bank account.
class Transaction {
  const Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.type,
    required this.category,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      type: TransactionType.values.byName(json['type'] as String),
      category: ExpenseCategory.values.byName(json['category'] as String),
    );
  }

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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'date': date.toIso8601String(),
      'type': type.name,
      'category': category.name,
    };
  }

  Transaction copyWith({
    String? title,
    double? amount,
    DateTime? date,
    TransactionType? type,
    ExpenseCategory? category,
  }) {
    return Transaction(
      id: id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      type: type ?? this.type,
      category: category ?? this.category,
    );
  }
}
