/// A recurring bill, for demo data only.
///
/// Due dates and amounts are sample figures. Nothing here is a real bill
/// and no payment is ever made from the app.
class Bill {
  const Bill({
    required this.id,
    required this.name,
    required this.amount,
    required this.dueDate,
    required this.isPaid,
  });

  /// Stable id, e.g. `bill-rent-dec`.
  final String id;

  /// Display name, e.g. `House rent — December`.
  final String name;

  /// Amount in rupees.
  final double amount;

  /// Date the bill is due.
  final DateTime dueDate;

  /// True once the demo bill is marked paid.
  final bool isPaid;
}
