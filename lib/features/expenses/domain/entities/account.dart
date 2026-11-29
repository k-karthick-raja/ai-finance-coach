/// A bank account, for demo data only.
///
/// No real account is ever connected. Balances here are sample figures
/// shown on the dashboard in a later change.
class Account {
  const Account({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
  });

  /// Stable id, e.g. `main-savings`.
  final String id;

  /// Display name, e.g. `Main Savings`.
  final String name;

  /// Account type, e.g. `Savings` or `Current`.
  final String type;

  /// Balance in rupees, demo data only.
  final double balance;
}
