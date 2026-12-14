import 'package:ai_finance_coach/features/alerts/presentation/pages/alerts_page.dart';
import 'package:ai_finance_coach/features/expenses/data/repositories/demo_expense_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the low-balance checks with their figures',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: AlertsPage(repository: DemoExpenseRepository()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Alerts'), findsOneWidget);
    expect(find.text('2 things need attention'), findsOneWidget);
    expect(
      find.text('Projected balance after bills: ₹46,131'),
      findsOneWidget,
    );
    expect(
      find.text('Based on demo data as of 20 Nov 2026'),
      findsOneWidget,
    );
    expect(find.text('Warning'), findsOneWidget);
    expect(find.textContaining('₹2,119 short'), findsOneWidget);
    expect(find.text('Watch'), findsOneWidget);
    expect(find.textContaining('₹13,550'), findsOneWidget);
    expect(find.textContaining('₹34,649'), findsOneWidget);
    expect(find.textContaining('53.3%'), findsOneWidget);
    expect(find.text('On track'), findsNWidgets(2));
    expect(find.text('Demo data only — no real money.'), findsOneWidget);
  });
}
