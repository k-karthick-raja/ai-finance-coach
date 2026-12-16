import 'package:ai_finance_coach/features/alerts/domain/entities/finance_alert.dart';
import 'package:ai_finance_coach/features/alerts/presentation/cubit/alerts_cubit.dart';
import 'package:ai_finance_coach/features/alerts/presentation/cubit/alerts_state.dart';
import 'package:ai_finance_coach/features/expenses/data/repositories/demo_expense_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('alerts come from the demo data', () async {
    final cubit = AlertsCubit(DemoExpenseRepository());
    await cubit.loadAlerts();

    final state = cubit.state;
    expect(state, isA<AlertsLoaded>());
    final summary = (state as AlertsLoaded).summary;

    expect(summary.asOf, DateTime(2026, 11, 20));
    expect(summary.attentionCount, 2);
    expect(summary.projectedBalance, 46131);
    expect(summary.alerts.length, 4);
    expect(summary.alerts.first.kind, FinanceAlertKind.billCoverage);
    expect(summary.alerts.first.severity, FinanceAlertSeverity.warning);
    expect(
      summary.topAlert?.title,
      'Upcoming bills are more than Everyday Spending',
    );

    await cubit.close();
  });
}
