import 'dart:math' as math;

import '../../../../core/format/app_format.dart';
import '../../../expenses/domain/entities/account.dart';
import '../../../expenses/domain/entities/bill.dart';
import '../../../expenses/domain/entities/transaction.dart';
import '../entities/coach_tip.dart';

/// Rule-based coach tips on the demo data.
///
/// Six fixed rules, checked in urgency order: upcoming bills against
/// the safe (spending-account) balance, rent against salary, a planned
/// EMI against salary, the month's spending pace against income, bills
/// covered with a surplus left over, and a calm default when no risk
/// rule fires. At most three tips are shown. The rules are
/// deterministic — the same data always gives the same tips in the
/// same order, and no model touches the numbers.
class CoachTipEngine {
  const CoachTipEngine();

  /// Most tips shown at once.
  static const int maxTips = 3;

  /// How far ahead unpaid bills count as upcoming.
  static const int billsHorizonDays = 30;

  /// Rent above this share of salary raises a tip.
  static const double rentGuardrailShare = 0.4;

  /// A planned EMI above this share of salary raises a tip.
  static const double emiGuardrailShare = 0.4;

  /// Projected spending above this share of income raises a tip.
  static const double paceGuardrailShare = 0.8;

  /// Runs every rule against one snapshot of the data.
  ///
  /// [asOf] is the date the tips are based on — the latest demo
  /// transaction date, so results follow the demo data instead of the
  /// device calendar. [plannedMonthlyEmi] is the EMI being considered
  /// in the planner, when there is one; the EMI rule only runs then.
  CoachTipsSummary evaluate({
    required List<Account> accounts,
    required List<Transaction> transactions,
    required List<Bill> bills,
    required DateTime asOf,
    double? plannedMonthlyEmi,
  }) {
    final totalBalance =
        accounts.fold<double>(0, (sum, account) => sum + account.balance);
    final spendingAccount = _spendingAccount(accounts);
    // The safe balance is what bills are paid from: the spending
    // account when there is one, otherwise the total balance.
    final safeBalance = spendingAccount?.balance ?? totalBalance;
    final safeBalanceName = spendingAccount?.name ?? 'your total balance';

    final horizon = asOf.add(const Duration(days: billsHorizonDays));
    final upcomingBills = bills
        .where((bill) => !bill.isPaid && !bill.dueDate.isAfter(horizon))
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final upcomingBillsTotal =
        upcomingBills.fold<double>(0, (sum, bill) => sum + bill.amount);

    final month = _latestMonth(transactions);

    final tips = <CoachTip>[
      if (upcomingBillsTotal > safeBalance)
        _billsExceedSafeBalance(
          upcomingBills: upcomingBills,
          upcomingBillsTotal: upcomingBillsTotal,
          safeBalance: safeBalance,
          safeBalanceName: safeBalanceName,
        ),
      if (month != null && month.income > 0 && month.rent > 0)
        ..._rentShare(month),
      if (month != null &&
          month.income > 0 &&
          plannedMonthlyEmi != null &&
          plannedMonthlyEmi > 0)
        ..._emiShare(month: month, plannedMonthlyEmi: plannedMonthlyEmi),
      if (month != null && month.income > 0)
        ..._spendingPace(month: month, asOf: asOf),
      if (upcomingBillsTotal > 0 && safeBalance > upcomingBillsTotal)
        _bufferSurplus(
          upcomingBillsTotal: upcomingBillsTotal,
          safeBalance: safeBalance,
          safeBalanceName: safeBalanceName,
        ),
    ];

    if (tips.isEmpty) {
      tips.add(
        _calmDefault(
          upcomingBillsTotal: upcomingBillsTotal,
          safeBalance: safeBalance,
          safeBalanceName: safeBalanceName,
        ),
      );
    }

    return CoachTipsSummary(
      asOf: asOf,
      tips: tips.take(maxTips).toList(),
    );
  }

  /// The spending account is the lowest-balance current account.
  Account? _spendingAccount(List<Account> accounts) {
    final current = accounts.where((account) => account.type == 'Current');
    if (current.isEmpty) {
      return null;
    }
    return current.reduce(
      (a, b) => a.balance <= b.balance ? a : b,
    );
  }

  /// Totals for the latest month present in the transactions.
  _MonthTotals? _latestMonth(List<Transaction> transactions) {
    if (transactions.isEmpty) {
      return null;
    }
    final latestDate = transactions
        .map((transaction) => transaction.date)
        .reduce((a, b) => a.isAfter(b) ? a : b);
    final monthTransactions = transactions.where(
      (transaction) =>
          transaction.date.year == latestDate.year &&
          transaction.date.month == latestDate.month,
    );
    var income = 0.0;
    var expense = 0.0;
    final byCategory = <ExpenseCategory, double>{};
    for (final transaction in monthTransactions) {
      if (transaction.type == TransactionType.income) {
        income += transaction.amount;
      } else {
        expense += transaction.amount;
        byCategory.update(
          transaction.category,
          (amount) => amount + transaction.amount,
          ifAbsent: () => transaction.amount,
        );
      }
    }
    return _MonthTotals(
      month: DateTime(latestDate.year, latestDate.month),
      income: income,
      expense: expense,
      byCategory: byCategory,
    );
  }

  CoachTip _billsExceedSafeBalance({
    required List<Bill> upcomingBills,
    required double upcomingBillsTotal,
    required double safeBalance,
    required String safeBalanceName,
  }) {
    final shortfall = upcomingBillsTotal - safeBalance;
    return CoachTip(
      kind: CoachTipKind.billCoverage,
      title: 'Keep money aside for upcoming bills',
      reason: '${formatRupees(upcomingBillsTotal)} in bills are due by '
          '${formatDayMonth(upcomingBills.last.dueDate)}, but '
          '$safeBalanceName has ${formatRupees(safeBalance)} — '
          '${formatRupees(shortfall)} short.',
      action: 'Keep aside ${formatRupees(shortfall)} before optional '
          'spending.',
    );
  }

  List<CoachTip> _rentShare(_MonthTotals month) {
    final share = month.rent / month.income;
    if (share <= rentGuardrailShare) {
      return const [];
    }
    final next = month.largestCategoryExcluding(ExpenseCategory.rent);
    final action = next == null
        ? 'Review your other spending before adding a new EMI.'
        : 'Review ${categoryLabel(next.key).toLowerCase()} '
            '(${formatRupees(next.value)}) before adding a new EMI.';
    return [
      CoachTip(
        kind: CoachTipKind.rentShare,
        title: 'Rent is your biggest pressure',
        reason: 'Rent is ${formatRupees(month.rent)} — '
            '${formatShare(share)} of your '
            '${formatRupees(month.income)} salary, above the '
            '${formatShare(rentGuardrailShare)} guardrail.',
        action: action,
      ),
    ];
  }

  List<CoachTip> _emiShare({
    required _MonthTotals month,
    required double plannedMonthlyEmi,
  }) {
    final share = plannedMonthlyEmi / month.income;
    if (share <= emiGuardrailShare) {
      return const [];
    }
    return [
      CoachTip(
        kind: CoachTipKind.emiShare,
        title: 'This EMI is heavy for your salary',
        reason: 'A ${formatRupees(plannedMonthlyEmi)} monthly EMI is '
            '${formatShare(share)} of your '
            '${formatRupees(month.income)} salary, above the '
            '${formatShare(emiGuardrailShare)} guardrail.',
        action: 'Try a longer tenure or a lower amount in the planner '
            'and compare the total interest.',
      ),
    ];
  }

  List<CoachTip> _spendingPace({
    required _MonthTotals month,
    required DateTime asOf,
  }) {
    final daysInMonth =
        DateTime(month.month.year, month.month.month + 1, 0).day;
    final elapsedDays = asOf.year == month.month.year &&
            asOf.month == month.month.month
        ? math.min(asOf.day, daysInMonth)
        : daysInMonth;
    // Rent is a fixed monthly payment already made, so it counts once.
    // Everything else is paced by the days elapsed so far.
    final otherSpending = month.expense - month.rent;
    final projected =
        month.rent + otherSpending / elapsedDays * daysInMonth;
    final share = projected / month.income;
    if (share <= paceGuardrailShare) {
      return const [];
    }
    final largest = month.largestCategoryExcluding(null);
    final action = largest == null
        ? 'Check your largest category first.'
        : 'Check ${categoryLabel(largest.key).toLowerCase()} first — '
            'it is ${formatRupees(largest.value)} so far.';
    return [
      CoachTip(
        kind: CoachTipKind.spendingPace,
        title: 'Spending is moving faster than planned',
        reason: 'At the current pace, ${month.monthName} spending lands '
            'near ${formatRupees(projected)} — ${formatShare(share)} '
            'of the ${formatRupees(month.income)} income, above the '
            '${formatShare(paceGuardrailShare)} guardrail.',
        action: action,
      ),
    ];
  }

  CoachTip _bufferSurplus({
    required double upcomingBillsTotal,
    required double safeBalance,
    required String safeBalanceName,
  }) {
    final surplus = safeBalance - upcomingBillsTotal;
    return CoachTip(
      kind: CoachTipKind.bufferSurplus,
      title: 'Bills are covered, with money to spare',
      reason: 'Upcoming bills are ${formatRupees(upcomingBillsTotal)} '
          'and $safeBalanceName has ${formatRupees(safeBalance)}, '
          'leaving ${formatRupees(surplus)} spare.',
      action: 'Move the ${formatRupees(surplus)} surplus to savings '
          'instead of leaving it idle.',
    );
  }

  CoachTip _calmDefault({
    required double upcomingBillsTotal,
    required double safeBalance,
    required String safeBalanceName,
  }) {
    final reason = upcomingBillsTotal > 0
        ? 'Upcoming bills of ${formatRupees(upcomingBillsTotal)} are '
            'covered by $safeBalanceName '
            '(${formatRupees(safeBalance)}).'
        : 'No unpaid bills are due in the next $billsHorizonDays days.';
    return CoachTip(
      kind: CoachTipKind.calmDefault,
      title: 'Nothing needs attention right now',
      reason: reason,
      action: 'Keep checking alerts before large spending.',
    );
  }
}

/// Income and spending totals for the latest month in the data.
class _MonthTotals {
  const _MonthTotals({
    required this.month,
    required this.income,
    required this.expense,
    required this.byCategory,
  });

  final DateTime month;
  final double income;
  final double expense;
  final Map<ExpenseCategory, double> byCategory;

  /// Rent paid in the month, if any.
  double get rent => byCategory[ExpenseCategory.rent] ?? 0;

  /// Month name only, e.g. `November`.
  String get monthName => formatMonthYear(month).split(' ').first;

  /// The biggest spending category, skipping [excluded] when given.
  MapEntry<ExpenseCategory, double>? largestCategoryExcluding(
    ExpenseCategory? excluded,
  ) {
    MapEntry<ExpenseCategory, double>? largest;
    for (final entry in byCategory.entries) {
      if (entry.key == excluded) {
        continue;
      }
      if (largest == null || entry.value > largest.value) {
        largest = entry;
      }
    }
    return largest;
  }
}
