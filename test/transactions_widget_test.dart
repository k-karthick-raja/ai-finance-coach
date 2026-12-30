import 'package:ai_finance_coach/features/expenses/data/repositories/demo_expense_repository.dart';
import 'package:ai_finance_coach/features/expenses/presentation/pages/transactions_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: TransactionsPage(repository: DemoExpenseRepository()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows all 12 transactions, newest first', (tester) async {
    // All 12 rows must fit on screen: ListView only builds visible rows.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpPage(tester);

    expect(find.text('Transactions'), findsOneWidget);
    expect(
      find.text('12 transactions · ₹65,000 in · ₹27,099 spent'),
      findsOneWidget,
    );
    expect(find.text('Weekly groceries'), findsNWidgets(3));
    expect(find.text('Salary — November'), findsOneWidget);
    expect(find.text('Saved on this device. Tap a row to edit it.'), findsOneWidget);
  });

  testWidgets('filtering by Groceries shows only groceries', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('Groceries · 3'));
    await tester.pumpAndSettle();

    expect(find.text('3 transactions · ₹6,640 spent'), findsOneWidget);
    expect(find.text('Weekly groceries'), findsNWidgets(3));
    expect(find.text('House rent'), findsNothing);
    expect(find.text('Salary — November'), findsNothing);
  });

  testWidgets('adding a transaction from the + button shows it in the list',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpPage(tester);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('Add transaction'), findsWidgets);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Title'),
      'Filter coffee',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Amount (₹)'),
      '60',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add transaction'));
    await tester.pumpAndSettle();

    expect(find.text('Filter coffee'), findsOneWidget);
    expect(
      find.text('13 transactions · ₹65,000 in · ₹27,159 spent'),
      findsOneWidget,
    );
  });
}
