import 'package:ai_finance_coach/features/coach/domain/entities/coach_tip.dart';
import 'package:ai_finance_coach/features/coach/domain/services/coach_tip_engine.dart';
import 'package:ai_finance_coach/features/expenses/data/datasources/demo_data_source.dart';
import 'package:ai_finance_coach/features/expenses/domain/entities/account.dart';
import 'package:ai_finance_coach/features/expenses/domain/entities/bill.dart';
import 'package:ai_finance_coach/features/expenses/domain/entities/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const engine = CoachTipEngine();
  final asOf = DateTime(2026, 11, 20);

  const spending = Account(
    id: 'everyday',
    name: 'Everyday Spending',
    type: 'Current',
    balance: 5000,
  );

  Transaction salary(double amount) => Transaction(
        id: 'salary',
        title: 'Salary',
        amount: amount,
        date: DateTime(2026, 11, 1),
        type: TransactionType.income,
        category: ExpenseCategory.salary,
      );

  Transaction expense(
    String id,
    double amount,
    ExpenseCategory category, {
    int day = 3,
  }) =>
      Transaction(
        id: id,
        title: id,
        amount: amount,
        date: DateTime(2026, 11, day),
        type: TransactionType.expense,
        category: category,
      );

  Bill bill(double amount, {int month = 12, int day = 5}) => Bill(
        id: 'bill',
        name: 'Bill',
        amount: amount,
        dueDate: DateTime(2026, month, day),
        isPaid: false,
      );

  test('demo data gives the bills tip with the exact shortfall', () {
    final data = DemoDataSource();
    final summary = engine.evaluate(
      accounts: data.accounts,
      transactions: data.transactions,
      bills: data.bills,
      asOf: asOf,
      plannedMonthlyEmi: 10871,
    );

    expect(summary.tips.length, 1);
    final tip = summary.tips.single;
    expect(tip.kind, CoachTipKind.billCoverage);
    expect(tip.title, 'Keep money aside for upcoming bills');
    expect(tip.reason, contains('₹14,519'));
    expect(tip.reason, contains('₹12,400'));
    expect(tip.reason, contains('₹2,119 short'));
    expect(tip.action, contains('₹2,119'));
  });

  test('same data always gives the same tips in the same order', () {
    final data = DemoDataSource();
    List<String> titles() => engine
        .evaluate(
          accounts: data.accounts,
          transactions: data.transactions,
          bills: data.bills,
          asOf: asOf,
        )
        .tips
        .map((tip) => tip.title)
        .toList();

    expect(titles(), titles());
  });

  test('bills equal to the safe balance are covered, not a warning', () {
    final summary = engine.evaluate(
      accounts: const [spending],
      transactions: const [],
      bills: [bill(5000)],
      asOf: asOf,
    );

    expect(summary.tips.length, 1);
    expect(summary.tips.single.kind, CoachTipKind.calmDefault);
    expect(summary.tips.single.reason, contains('covered'));
  });

  test('bills covered with a surplus suggest moving it to savings', () {
    final summary = engine.evaluate(
      accounts: const [spending],
      transactions: const [],
      bills: [bill(1000)],
      asOf: asOf,
    );

    expect(summary.tips.length, 1);
    final tip = summary.tips.single;
    expect(tip.kind, CoachTipKind.bufferSurplus);
    expect(tip.reason, contains('₹4,000 spare'));
    expect(tip.action, contains('₹4,000'));
    expect(tip.action, contains('savings'));
  });

  test('no bills and no risk gives the calm default tip', () {
    final summary = engine.evaluate(
      accounts: const [spending],
      transactions: const [],
      bills: const [],
      asOf: asOf,
    );

    expect(summary.tips.length, 1);
    expect(summary.tips.single.kind, CoachTipKind.calmDefault);
    expect(
      summary.tips.single.action,
      'Keep checking alerts before large spending.',
    );
  });

  test('rent at exactly 40% of salary does not fire, just above does',
      () {
    CoachTipsSummary withRent(double rent) => engine.evaluate(
          accounts: const [spending],
          transactions: [
            salary(10000),
            expense('rent', rent, ExpenseCategory.rent, day: 2),
            expense('groceries', 1000, ExpenseCategory.groceries),
          ],
          bills: const [],
          asOf: asOf,
        );

    expect(
      withRent(4000).tips.map((tip) => tip.kind),
      isNot(contains(CoachTipKind.rentShare)),
    );

    final above = withRent(4001);
    final tip = above.tips.firstWhere(
      (tip) => tip.kind == CoachTipKind.rentShare,
    );
    expect(tip.reason, contains('₹4,001'));
    expect(tip.action, contains('groceries'));
  });

  test('EMI at exactly 40% of salary does not fire, just above does',
      () {
    CoachTipsSummary withEmi(double emi) => engine.evaluate(
          accounts: const [spending],
          transactions: [
            salary(10000),
            expense('groceries', 500, ExpenseCategory.groceries),
          ],
          bills: const [],
          asOf: asOf,
          plannedMonthlyEmi: emi,
        );

    expect(
      withEmi(4000).tips.map((tip) => tip.kind),
      isNot(contains(CoachTipKind.emiShare)),
    );

    final tip = withEmi(4001).tips.firstWhere(
      (tip) => tip.kind == CoachTipKind.emiShare,
    );
    expect(tip.reason, contains('₹4,001'));
    expect(tip.action, contains('planner'));
  });

  test('pace at exactly 80% does not fire, just above does', () {
    CoachTipsSummary withSpending(double amount) => engine.evaluate(
          accounts: const [spending],
          transactions: [
            salary(10000),
            expense('groceries', amount, ExpenseCategory.groceries,
                day: 15),
          ],
          bills: const [],
          asOf: DateTime(2026, 11, 30),
        );

    expect(
      withSpending(8000).tips.map((tip) => tip.kind),
      isNot(contains(CoachTipKind.spendingPace)),
    );

    final tip = withSpending(8001).tips.firstWhere(
      (tip) => tip.kind == CoachTipKind.spendingPace,
    );
    expect(tip.reason, contains('₹8,001'));
    expect(tip.action, contains('groceries'));
  });

  test('at most three tips, most urgent first', () {
    final summary = engine.evaluate(
      accounts: const [
        Account(
          id: 'everyday',
          name: 'Everyday Spending',
          type: 'Current',
          balance: 1000,
        ),
      ],
      transactions: [
        salary(10000),
        expense('rent', 5000, ExpenseCategory.rent, day: 2),
        expense('groceries', 4000, ExpenseCategory.groceries),
      ],
      bills: [bill(6000)],
      asOf: DateTime(2026, 11, 30),
      plannedMonthlyEmi: 5000,
    );

    expect(summary.tips.length, 3);
    expect(
      summary.tips.map((tip) => tip.kind).toList(),
      [
        CoachTipKind.billCoverage,
        CoachTipKind.rentShare,
        CoachTipKind.emiShare,
      ],
    );
  });
}
