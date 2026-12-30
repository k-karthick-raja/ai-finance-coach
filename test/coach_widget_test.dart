import 'package:ai_finance_coach/app/app.dart';
import 'package:ai_finance_coach/features/coach/presentation/pages/coach_page.dart';
import 'package:ai_finance_coach/features/expenses/data/repositories/demo_expense_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the coach tip with its figures',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: CoachPage(repository: DemoExpenseRepository()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Coach'), findsOneWidget);
    expect(find.text('1 tip for you'), findsOneWidget);
    expect(
      find.text('Based on demo data as of 20 Nov 2026'),
      findsOneWidget,
    );
    expect(
      find.text('Keep money aside for upcoming bills'),
      findsOneWidget,
    );
    expect(find.textContaining('₹2,119 short'), findsOneWidget);
    expect(
      find.textContaining('Keep aside ₹2,119'),
      findsOneWidget,
    );
    expect(find.text('Demo data only — no real money.'), findsOneWidget);
  });

  testWidgets('View tips on the dashboard opens the coach screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      AiFinanceCoachApp(repository: DemoExpenseRepository()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Coach tip'), findsOneWidget);
    expect(
      find.text('Keep money aside for upcoming bills'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('View tips'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('View tips'));
    await tester.pumpAndSettle();

    expect(find.text('Coach'), findsOneWidget);
    expect(find.text('1 tip for you'), findsOneWidget);
  });
}
