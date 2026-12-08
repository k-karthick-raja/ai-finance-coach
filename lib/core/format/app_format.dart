import '../../features/expenses/domain/entities/transaction.dart';

const _months = <String>[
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

const _monthNames = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// Rupees with Indian digit grouping, e.g. `₹60,650`.
String formatRupees(double amount) {
  final digits = amount.round().toString();
  if (digits.length <= 3) {
    return '₹$digits';
  }
  final lastThree = digits.substring(digits.length - 3);
  var head = digits.substring(0, digits.length - 3);
  final groups = <String>[];
  while (head.length > 2) {
    groups.insert(0, head.substring(head.length - 2));
    head = head.substring(0, head.length - 2);
  }
  groups.insert(0, head);
  return '₹${groups.join(',')},$lastThree';
}

/// Day and short month, e.g. `2 Dec`.
String formatDayMonth(DateTime date) =>
    '${date.day} ${_months[date.month - 1]}';

/// Full month and year, e.g. `November 2026`.
String formatMonthYear(DateTime date) =>
    '${_monthNames[date.month - 1]} ${date.year}';

/// Share of a total as a percentage with one decimal, e.g. `44.3%`.
String formatShare(double share) =>
    '${(share * 100).toStringAsFixed(1)}%';

/// Display name for a spending category.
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
