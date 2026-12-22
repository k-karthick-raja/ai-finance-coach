import 'package:ai_finance_coach/features/coach/domain/entities/coach_tip.dart';
import 'package:ai_finance_coach/features/coach/presentation/cubit/coach_cubit.dart';
import 'package:ai_finance_coach/features/coach/presentation/cubit/coach_state.dart';
import 'package:ai_finance_coach/features/expenses/data/repositories/demo_expense_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('coach tips come from the demo data', () async {
    final cubit = CoachCubit(DemoExpenseRepository());
    await cubit.loadTips();

    final state = cubit.state;
    expect(state, isA<CoachLoaded>());
    final summary = (state as CoachLoaded).summary;

    expect(summary.asOf, DateTime(2026, 11, 20));
    expect(summary.tips.length, 1);
    expect(summary.tips.single.kind, CoachTipKind.billCoverage);
    expect(
      summary.tips.single.title,
      'Keep money aside for upcoming bills',
    );
    expect(summary.tips.single.reason, contains('₹2,119 short'));

    await cubit.close();
  });
}
