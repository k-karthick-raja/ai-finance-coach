import 'dart:math' as math;

import '../../../../core/format/app_format.dart';
import '../../../expenses/domain/entities/account.dart';
import '../../../expenses/domain/entities/bill.dart';
import '../../../expenses/domain/entities/transaction.dart';
import '../entities/finance_alert.dart';

/// Rule-based low-balance checks on the demo data.
///
/// Four fixed rules: upcoming bills against the spending-account
/// balance, the spending-account buffer, the month's spending pace
/// against income, and the balance left after upcoming bills. The
/// checks are deterministic — the same data always gives the same
/// result, and no model touches the numbers.
class LowBalanceAlertEngine {
  const LowBalanceAlertEngine();

  /// How far ahead unpaid bills count as upcoming.
  static const int billsHorizonDays = 30;

  /// Smallest buffer the spending account should keep, in rupees.
  static const double minimumBuffer = 10000;

  /// Share of the latest month's spending used as the buffer target
  /// when that is higher than [minimumBuffer].
  static const double bufferShareOfSpending = 0.5;

  /// Projected spending above this share of income raises a warning.
  static const double paceGuardrailShare = 0.8;

  /// Runs every check against one snapshot of the data.
  ///
  /// [asOf] is the date the checks are based on — the latest demo
  /// transaction date, so results follow the demo data instead of the
  /// device calendar.
  FinanceAlertSummary evaluate({
    required List<Account> accounts,
    required List<Transaction> transactions,
    required List<Bill> bills,
    required DateTime asOf,
  }) {
    final totalBalance =
        accounts.fold<double>(0, (sum, account) => sum + account.balance);
    final spendingAccount = _spendingAccount(accounts);

    final horizon = asOf.add(const Duration(days: billsHorizonDays));
    final upcomingBills = bills
        .where((bill) => !bill.isPaid && !bill.dueDate.isAfter(horizon))
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final upcomingBillsTotal =
        upcomingBills.fold<double>(0, (sum, bill) => sum + bill.amount);
    final projectedBalance = totalBalance - upcomingBillsTotal;

    final month = _latestMonth(transactions);

    final alerts = <FinanceAlert>[
      if (spendingAccount != null)
        _billCoverage(
          accounts: accounts,
          spendingAccount: spendingAccount,
          totalBalance: totalBalance,
          upcomingBills: upcomingBills,
          upcomingBillsTotal: upcomingBillsTotal,
          asOf: asOf,
        ),
      if (spendingAccount != null)
        _spendingBuffer(
          spendingAccount: spendingAccount,
          month: month,
          billShortfall: spendingAccount.balance < upcomingBillsTotal
              ? upcomingBillsTotal - spendingAccount.balance
              : 0,
        ),
      if (month != null && month.income > 0)
        _spendingPace(month: month, asOf: asOf),
      _projectedBalance(
        upcomingBillsTotal: upcomingBillsTotal,
        projectedBalance: projectedBalance,
        month: month,
      ),
    ];

    // Most serious first, keeping the rule order inside each severity.
    // List.sort is not stable, so the original index breaks ties.
    final indexed = alerts.asMap().entries.toList()
      ..sort((a, b) {
        final bySeverity =
            a.value.severity.index.compareTo(b.value.severity.index);
        return bySeverity != 0 ? bySeverity : a.key.compareTo(b.key);
      });
    final sorted = indexed.map((entry) => entry.value).toList();

    return FinanceAlertSummary(
      asOf: asOf,
      totalBalance: totalBalance,
      upcomingBillsTotal: upcomingBillsTotal,
      projectedBalance: projectedBalance,
      attentionCount: sorted.where((alert) => alert.needsAttention).length,
      alerts: sorted,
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
    var rent = 0.0;
    for (final transaction in monthTransactions) {
      if (transaction.type == TransactionType.income) {
        income += transaction.amount;
      } else {
        expense += transaction.amount;
        if (transaction.category == ExpenseCategory.rent) {
          rent += transaction.amount;
        }
      }
    }
    return _MonthTotals(
      month: DateTime(latestDate.year, latestDate.month),
      income: income,
      expense: expense,
      rent: rent,
    );
  }

  FinanceAlert _billCoverage({
    required List<Account> accounts,
    required Account spendingAccount,
    required double totalBalance,
    required List<Bill> upcomingBills,
    required double upcomingBillsTotal,
    required DateTime asOf,
  }) {
    const explanation =
        'Bills due in the next $billsHorizonDays days are compared with '
        'the spending-account balance.';

    final overdue = upcomingBills
        .where((bill) => bill.dueDate.isBefore(asOf))
        .toList();
    if (overdue.isNotEmpty) {
      final first = overdue.first;
      return FinanceAlert(
        kind: FinanceAlertKind.billCoverage,
        severity: FinanceAlertSeverity.critical,
        title: '${first.name} is overdue',
        message: '${formatRupees(first.amount)} was due '
            '${formatDayMonth(first.dueDate)} and is still unpaid.',
        action: 'Keep aside ${formatRupees(upcomingBillsTotal)} for the '
            'unpaid bills due in the next $billsHorizonDays days.',
        explanation: explanation,
      );
    }

    if (upcomingBills.isEmpty) {
      return const FinanceAlert(
        kind: FinanceAlertKind.billCoverage,
        severity: FinanceAlertSeverity.onTrack,
        title: 'No bills due soon',
        message: 'No unpaid bills are due in the next '
            '$billsHorizonDays days.',
        action: 'No action needed.',
        explanation: explanation,
      );
    }

    final lastDue = upcomingBills.last.dueDate;
    final firstDue = upcomingBills.first.dueDate;
    final shortfall = upcomingBillsTotal - spendingAccount.balance;

    if (totalBalance < upcomingBillsTotal) {
      return FinanceAlert(
        kind: FinanceAlertKind.billCoverage,
        severity: FinanceAlertSeverity.critical,
        title: 'Upcoming bills are more than your total balance',
        message: '${formatRupees(upcomingBillsTotal)} in bills are due '
            'by ${formatDayMonth(lastDue)}, but the total balance is '
            '${formatRupees(totalBalance)}.',
        action: 'This needs attention before '
            '${formatDayMonth(firstDue)}.',
        explanation: explanation,
      );
    }

    if (shortfall > 0) {
      final other = _largestOtherAccount(accounts, spendingAccount);
      final from = other == null ? '' : ' from ${other.name}';
      return FinanceAlert(
        kind: FinanceAlertKind.billCoverage,
        severity: FinanceAlertSeverity.warning,
        title: 'Upcoming bills are more than ${spendingAccount.name}',
        message: '${formatRupees(upcomingBillsTotal)} in bills are due '
            'by ${formatDayMonth(lastDue)}, but ${spendingAccount.name} '
            'has ${formatRupees(spendingAccount.balance)}. That is '
            '${formatRupees(shortfall)} short.',
        action: 'Move or keep aside ${formatRupees(shortfall)}$from '
            'before ${formatDayMonth(firstDue)}.',
        explanation: explanation,
      );
    }

    return FinanceAlert(
      kind: FinanceAlertKind.billCoverage,
      severity: FinanceAlertSeverity.onTrack,
      title: 'Upcoming bills are covered',
      message: '${formatRupees(upcomingBillsTotal)} in bills are due by '
          '${formatDayMonth(lastDue)}, and ${spendingAccount.name} has '
          '${formatRupees(spendingAccount.balance)}.',
      action: 'No action needed.',
      explanation: explanation,
    );
  }

  /// The biggest account that is not the spending account, if any.
  Account? _largestOtherAccount(List<Account> accounts, Account spending) {
    final others = accounts.where((account) => account.id != spending.id);
    if (others.isEmpty) {
      return null;
    }
    return others.reduce((a, b) => a.balance >= b.balance ? a : b);
  }

  FinanceAlert _spendingBuffer({
    required Account spendingAccount,
    required _MonthTotals? month,
    required double billShortfall,
  }) {
    final target = math.max(
      minimumBuffer,
      (month?.expense ?? 0) * bufferShareOfSpending,
    );
    final monthName = month?.monthName;
    final explanation = monthName == null
        ? 'The buffer target has a ${formatRupees(minimumBuffer)} minimum.'
        : 'The buffer target is half of $monthName spending so far, '
            'with a ${formatRupees(minimumBuffer)} minimum.';

    if (spendingAccount.balance < target) {
      final topUp = target - spendingAccount.balance;
      final billNote = billShortfall >= topUp && billShortfall > 0
          ? ' The ${formatRupees(billShortfall)} bill top-up above '
              'covers this too.'
          : '';
      return FinanceAlert(
        kind: FinanceAlertKind.spendingBuffer,
        severity: FinanceAlertSeverity.watch,
        title: '${spendingAccount.name} buffer is getting low',
        message: 'The balance is ${formatRupees(spendingAccount.balance)}, '
            'below the ${formatRupees(target)} buffer target.',
        action: 'Top it up by about ${formatRupees(topUp)}.$billNote',
        explanation: explanation,
      );
    }

    return FinanceAlert(
      kind: FinanceAlertKind.spendingBuffer,
      severity: FinanceAlertSeverity.onTrack,
      title: '${spendingAccount.name} buffer looks healthy',
      message: 'The balance is ${formatRupees(spendingAccount.balance)}, '
          'above the ${formatRupees(target)} buffer target.',
      action: 'No action needed.',
      explanation: explanation,
    );
  }

  FinanceAlert _spendingPace({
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
    final guardrail = month.income * paceGuardrailShare;
    final monthName = month.monthName;

    final severity = share > 1
        ? FinanceAlertSeverity.critical
        : share > paceGuardrailShare
            ? FinanceAlertSeverity.warning
            : FinanceAlertSeverity.onTrack;
    final title = switch (severity) {
      FinanceAlertSeverity.critical =>
        '$monthName spending pace is over income',
      FinanceAlertSeverity.warning => '$monthName spending pace is high',
      _ => '$monthName spending pace is on track',
    };
    final action = severity == FinanceAlertSeverity.onTrack
        ? 'No action needed. The guardrail is '
            '${formatShare(paceGuardrailShare)} of income '
            '(${formatRupees(guardrail)}).'
        : 'Slow non-essential spending for the rest of $monthName. '
            'The guardrail is ${formatShare(paceGuardrailShare)} of '
            'income (${formatRupees(guardrail)}).';

    return FinanceAlert(
      kind: FinanceAlertKind.spendingPace,
      severity: severity,
      title: title,
      message: 'At the current pace, $monthName spending lands near '
          '${formatRupees(projected)} — ${formatShare(share)} of the '
          '${formatRupees(month.income)} income.',
      action: action,
      explanation: 'Rent is counted once; other spending is paced over '
          'the first $elapsedDays days of $monthName.',
    );
  }

  FinanceAlert _projectedBalance({
    required double upcomingBillsTotal,
    required double projectedBalance,
    required _MonthTotals? month,
  }) {
    final floor = month?.expense ?? 0;
    final monthName = month?.monthName;
    final explanation = monthName == null
        ? 'The projected balance is the total balance after upcoming '
            'bills.'
        : 'The safety floor is one month of $monthName spending '
            '(${formatRupees(floor)}).';

    if (projectedBalance < 0) {
      return FinanceAlert(
        kind: FinanceAlertKind.projectedBalance,
        severity: FinanceAlertSeverity.critical,
        title: 'Balance after upcoming bills goes below zero',
        message: 'After the ${formatRupees(upcomingBillsTotal)} in '
            'upcoming bills, the projected balance is '
            '${formatRupees(projectedBalance.abs())} short.',
        action: 'This needs attention before the bills are due.',
        explanation: explanation,
      );
    }

    if (projectedBalance < floor) {
      return FinanceAlert(
        kind: FinanceAlertKind.projectedBalance,
        severity: FinanceAlertSeverity.warning,
        title: 'Balance after upcoming bills is getting low',
        message: 'After the ${formatRupees(upcomingBillsTotal)} in '
            'upcoming bills, the projected balance is '
            '${formatRupees(projectedBalance)}.',
        action: 'Keep an eye on spending until the next income.',
        explanation: explanation,
      );
    }

    final cover = floor > 0
        ? ' That is about ${(projectedBalance / floor).toStringAsFixed(1)}× '
            '$monthName spending so far.'
        : '';
    return FinanceAlert(
      kind: FinanceAlertKind.projectedBalance,
      severity: FinanceAlertSeverity.onTrack,
      title: 'Balance after upcoming bills looks safe',
      message: 'After the ${formatRupees(upcomingBillsTotal)} in '
          'upcoming bills, the projected balance is '
          '${formatRupees(projectedBalance)}.',
      action: 'No action needed.$cover',
      explanation: explanation,
    );
  }
}

/// Income and spending totals for the latest month in the data.
class _MonthTotals {
  const _MonthTotals({
    required this.month,
    required this.income,
    required this.expense,
    required this.rent,
  });

  final DateTime month;
  final double income;
  final double expense;
  final double rent;

  /// Month name only, e.g. `November`.
  String get monthName => formatMonthYear(month).split(' ').first;
}
