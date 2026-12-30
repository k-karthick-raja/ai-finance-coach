import 'package:ai_finance_coach/app/app.dart';
import 'package:ai_finance_coach/features/expenses/data/repositories/demo_expense_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App starts on the dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(
      AiFinanceCoachApp(repository: DemoExpenseRepository()),
    );

    expect(find.text('AI Finance Coach'), findsOneWidget);
  });
}
