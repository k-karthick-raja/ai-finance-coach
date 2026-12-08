import 'package:ai_finance_coach/app/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Dashboard shows balance, spending and upcoming bills',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AiFinanceCoachApp());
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
    await tester.pumpWidget(const AiFinanceCoachApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('See full breakdown'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('See full breakdown'));
    await tester.pumpAndSettle();

    expect(find.text('Spending insights'), findsOneWidget);
    expect(find.text('44.3%'), findsOneWidget);
  });
}
