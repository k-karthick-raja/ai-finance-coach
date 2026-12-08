import 'package:ai_finance_coach/features/expenses/data/repositories/demo_expense_repository.dart';
import 'package:ai_finance_coach/features/insights/presentation/pages/insights_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the November breakdown, biggest first',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: InsightsPage(repository: DemoExpenseRepository()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Spending insights'), findsOneWidget);
    expect(find.text('November 2026 spending'), findsOneWidget);
    expect(find.text('₹27,099'), findsOneWidget);
    expect(find.text('of ₹65,000 in'), findsOneWidget);
    expect(find.text('Rent'), findsOneWidget);
    expect(find.text('₹12,000'), findsOneWidget);
    expect(find.text('44.3%'), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('3 transactions'), findsOneWidget);
    expect(find.text('24.5%'), findsOneWidget);
    expect(find.text('Entertainment'), findsOneWidget);
    expect(find.text('2.8%'), findsOneWidget);
    expect(find.text('Demo data only — no real money.'), findsOneWidget);
  });
}
