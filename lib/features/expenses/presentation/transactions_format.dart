import '../../domain/entities/transaction.dart';

/// Formats a rupee amount with Indian digit grouping, no decimals.
///
/// 65000 becomes ₹65,000, 2799 becomes ₹2,799.
String formatRupees(double amount) {
  final digits = amount.round().toString();
  if (digits.length <= 3) {
    return '₹$digits';
  }
  final tail = digits.substring(digits.length - 3);
  var head = digits.substring(0, digits.length - 3);
  final groups = <String>[];
  while (head.length > 2) {
    groups.insert(0, head.substring(head.length - 2));
    head = head.substring(0, head.length - 2);
  }
  groups.insert(0, head);
  return '₹${groups.join(',')},$tail';
}

/// Formats a date as "20 Nov 2026".
String formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

/// Short label for a spending category, e.g. "Groceries".
String categoryLabel(ExpenseCategory category) {
  switch (category) {
    case ExpenseCategory.groceries:
      return 'Groceries';
    case ExpenseCategory.food:
      return 'Food';
    case ExpenseCategory.transport:
      return 'Transport';
    case ExpenseCategory.rent:
      return 'Rent';
    case ExpenseCategory.utilities:
      return 'Utilities';
    case ExpenseCategory.entertainment:
      return 'Entertainment';
    case ExpenseCategory.shopping:
      return 'Shopping';
    case ExpenseCategory.salary:
      return 'Salary';
    case ExpenseCategory.other:
      return 'Other';
  }
}
