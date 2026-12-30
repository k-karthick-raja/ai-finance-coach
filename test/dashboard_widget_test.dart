import 'package:ai_finance_coach/app/app.dart';
import 'package:ai_finance_coach/features/expenses/data/repositories/demo_expense_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Dashboard shows balance, spending and upcoming bills',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      AiFinanceCoachApp(repository: DemoExpenseRepository()),
    );
    await tester.pumpAndSettle();

    expect(find.text('₹60,650'), findsOneWidget);
    expect(find.text('₹27,099'), findsOneWidget);
    expect(find.text('₹14,519'), findsOneWidget);
    expect(find.text('House rent — December'), findsOneWidget);
    expect(find.text('Due 2 Dec'), findsOneWidget);
    expect(find.text('Main Savings · Savings'), findsOneWidget);
    expect(find.text('Weekly groceries'), findsWidgets);
  });

  testWidgets('See full breakdown opens the insights screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      AiFinanceCoachApp(repository: DemoExpenseRepository()),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('See full breakdown'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('See full breakdown'));
    await tester.pumpAndSettle();

    expect(find.text('Spending insights'), findsOneWidget);
    expect(find.text('44.3%'), findsOneWidget);
  });

  testWidgets('View alerts opens the alerts screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      AiFinanceCoachApp(repository: DemoExpenseRepository()),
    );
    await tester.pumpAndSettle();

    expect(find.text('2 things need attention'), findsOneWidget);

    await tester.ensureVisible(find.text('View alerts'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('View alerts'));
    await tester.pumpAndSettle();

    expect(find.text('Alerts'), findsOneWidget);
    expect(find.textContaining('₹2,119 short'), findsOneWidget);
  });

  testWidgets('Open planner opens the planner screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      AiFinanceCoachApp(repository: DemoExpenseRepository()),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('₹14,519 in bills due by 8 Dec'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Open planner'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open planner'));
    await tester.pumpAndSettle();

    expect(find.text('EMI & bill planner'), findsOneWidget);
    expect(find.text('₹10,871'), findsOneWidget);
  });
}
