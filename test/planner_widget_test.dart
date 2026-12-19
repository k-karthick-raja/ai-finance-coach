import 'package:ai_finance_coach/features/expenses/data/repositories/demo_expense_repository.dart';
import 'package:ai_finance_coach/features/planner/presentation/pages/planner_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the default EMI and the bill plan',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: PlannerPage(repository: DemoExpenseRepository()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('EMI & bill planner'), findsOneWidget);
    expect(
      find.text('Based on demo data as of 20 Nov 2026'),
      findsOneWidget,
    );
    expect(find.text('₹5,00,000'), findsOneWidget);
    expect(find.text('₹10,871'), findsOneWidget);
    expect(find.text('₹1,52,273'), findsOneWidget);
    expect(find.text('₹6,52,273'), findsOneWidget);
    expect(
      find.text('16.7% of the demo monthly salary'),
      findsOneWidget,
    );
    expect(find.text('₹14,519 due in the next 30 days'), findsOneWidget);
    expect(find.text('House rent — December'), findsOneWidget);
    expect(find.text('2 Dec · in 12 days'), findsOneWidget);
    expect(find.text('Electricity — December'), findsOneWidget);
    expect(find.text('5 Dec · in 15 days'), findsOneWidget);
    expect(find.text('Broadband'), findsOneWidget);
    expect(find.text('8 Dec · in 18 days'), findsOneWidget);
    expect(find.text('Mobile recharge'), findsOneWidget);
    expect(find.text('Paid'), findsOneWidget);
    expect(find.textContaining('₹2,119 short'), findsOneWidget);
    expect(find.textContaining('₹46,131'), findsOneWidget);
    expect(find.text('Demo data only — no real money.'), findsOneWidget);
  });

  testWidgets('moving the amount slider changes the EMI',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: PlannerPage(repository: DemoExpenseRepository()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('₹10,871'), findsOneWidget);

    final slider = find.byType(Slider).first;
    await tester.tapAt(tester.getCenter(slider) + const Offset(150, 0));
    await tester.pumpAndSettle();

    expect(find.text('₹10,871'), findsNothing);
  });
}
