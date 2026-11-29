import 'package:ai_finance_coach/app/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App starts on the dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const AiFinanceCoachApp());

    expect(find.text('AI Finance Coach'), findsOneWidget);
  });
}
