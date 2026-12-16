import 'package:ai_finance_coach/features/alerts/domain/entities/finance_alert.dart';
import 'package:ai_finance_coach/features/alerts/domain/services/low_balance_alert_engine.dart';
import 'package:ai_finance_coach/features/expenses/data/datasources/demo_data_source.dart';
import 'package:ai_finance_coach/features/expenses/domain/entities/account.dart';
import 'package:ai_finance_coach/features/expenses/domain/entities/bill.dart';
import 'package:ai_finance_coach/features/expenses/domain/entities/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const engine = LowBalanceAlertEngine();
  final asOf = DateTime(2026, 11, 20);

  test('demo data gives two alerts to act on and two on track', () {
    final data = DemoDataSource();
    final summary = engine.evaluate(
      accounts: data.accounts,
      transactions: data.transactions,
      bills: data.bills,
      asOf: asOf,
    );

    expect(summary.totalBalance, 60650);
    expect(summary.upcomingBillsTotal, 14519);
    expect(summary.projectedBalance, 46131);
    expect(summary.attentionCount, 2);
    expect(summary.alerts.length, 4);

    final billCoverage = summary.alerts[0];
    expect(billCoverage.kind, FinanceAlertKind.billCoverage);
    expect(billCoverage.severity, FinanceAlertSeverity.warning);
    expect(
      billCoverage.title,
      'Upcoming bills are more than Everyday Spending',
    );
    expect(billCoverage.message, contains('₹2,119 short'));
    expect(billCoverage.action, contains('₹2,119'));
    expect(billCoverage.action, contains('Main Savings'));

    final buffer = summary.alerts[1];
    expect(buffer.kind, FinanceAlertKind.spendingBuffer);
    expect(buffer.severity, FinanceAlertSeverity.watch);
    expect(buffer.message, contains('₹13,550'));

    final pace = summary.alerts[2];
    expect(pace.kind, FinanceAlertKind.spendingPace);
    expect(pace.severity, FinanceAlertSeverity.onTrack);
    expect(pace.message, contains('₹34,649'));
    expect(pace.message, contains('53.3%'));

    final projected = summary.alerts[3];
    expect(projected.kind, FinanceAlertKind.projectedBalance);
    expect(projected.severity, FinanceAlertSeverity.onTrack);
    expect(projected.message, contains('₹46,131'));
  });

  test('paid bills and bills beyond 30 days do not count', () {
    final summary = engine.evaluate(
      accounts: const [
        Account(
          id: 'savings',
          name: 'Main Savings',
          type: 'Savings',
          balance: 50000,
        ),
        Account(
          id: 'everyday',
          name: 'Everyday Spending',
          type: 'Current',
          balance: 5000,
        ),
      ],
      transactions: const [],
      bills: [
        Bill(
          id: 'paid',
          name: 'Paid bill',
          amount: 9999,
          dueDate: DateTime(2026, 11, 25),
          isPaid: true,
        ),
        Bill(
          id: 'later',
          name: 'Later bill',
          amount: 8888,
          dueDate: DateTime(2026, 12, 21),
          isPaid: false,
        ),
        Bill(
          id: 'soon',
          name: 'Soon bill',
          amount: 1000,
          dueDate: DateTime(2026, 11, 25),
          isPaid: false,
        ),
      ],
      asOf: asOf,
    );

    expect(summary.upcomingBillsTotal, 1000);
    final billCoverage = summary.alerts.firstWhere(
      (alert) => alert.kind == FinanceAlertKind.billCoverage,
    );
    expect(billCoverage.severity, FinanceAlertSeverity.onTrack);
  });

  test('bills above the total balance are critical', () {
    final summary = engine.evaluate(
      accounts: const [
        Account(
          id: 'everyday',
          name: 'Everyday Spending',
          type: 'Current',
          balance: 3000,
        ),
      ],
      transactions: const [],
      bills: [
        Bill(
          id: 'rent',
          name: 'House rent',
          amount: 5000,
          dueDate: DateTime(2026, 11, 25),
          isPaid: false,
        ),
      ],
      asOf: asOf,
    );

    final billCoverage = summary.alerts.firstWhere(
      (alert) => alert.kind == FinanceAlertKind.billCoverage,
    );
    expect(billCoverage.severity, FinanceAlertSeverity.critical);
    expect(summary.projectedBalance, -2000);
  });

  test('an overdue unpaid bill is critical', () {
    final summary = engine.evaluate(
      accounts: const [
        Account(
          id: 'everyday',
          name: 'Everyday Spending',
          type: 'Current',
          balance: 50000,
        ),
      ],
      transactions: const [],
      bills: [
        Bill(
          id: 'electricity',
          name: 'Electricity',
          amount: 1500,
          dueDate: DateTime(2026, 11, 18),
          isPaid: false,
        ),
      ],
      asOf: asOf,
    );

    final billCoverage = summary.alerts.firstWhere(
      (alert) => alert.kind == FinanceAlertKind.billCoverage,
    );
    expect(billCoverage.severity, FinanceAlertSeverity.critical);
    expect(billCoverage.title, contains('overdue'));
  });

  test('spending pace above 80% of income is a warning', () {
    final summary = engine.evaluate(
      accounts: const [
        Account(
          id: 'everyday',
          name: 'Everyday Spending',
          type: 'Current',
          balance: 50000,
        ),
      ],
      transactions: [
        Transaction(
          id: 'salary',
          title: 'Salary — November',
          amount: 10000,
          date: DateTime(2026, 11, 1),
          type: TransactionType.income,
          category: ExpenseCategory.salary,
        ),
        Transaction(
          id: 'groceries',
          title: 'Weekly groceries',
          amount: 3000,
          date: DateTime(2026, 11, 5),
          type: TransactionType.expense,
          category: ExpenseCategory.groceries,
        ),
      ],
      bills: const [],
      asOf: DateTime(2026, 11, 10),
    );

    final pace = summary.alerts.firstWhere(
      (alert) => alert.kind == FinanceAlertKind.spendingPace,
    );
    // ₹3,000 in 10 days paces to ₹9,000 — 90% of the ₹10,000 income.
    expect(pace.severity, FinanceAlertSeverity.warning);
    expect(pace.message, contains('90.0%'));
  });
}
