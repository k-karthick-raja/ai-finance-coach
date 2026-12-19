import 'package:ai_finance_coach/features/planner/domain/services/emi_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calculator = EmiCalculator();

  test('default example: 5 lakh at 11% for 5 years', () {
    final result = calculator.calculate(
      amount: 500000,
      annualRatePercent: 11,
      years: 5,
      monthlySalary: 65000,
    );

    expect(result.monthlyEmi.round(), 10871);
    expect(result.totalInterest.round(), 152273);
    expect(result.totalPayable.round(), 652273);
    expect(result.salaryShare, closeTo(0.167, 0.001));
    expect(result.exceedsSalaryGuardrail, isFalse);
  });

  test('10 lakh at 9% for 7 years', () {
    final result = calculator.calculate(
      amount: 1000000,
      annualRatePercent: 9,
      years: 7,
      monthlySalary: 65000,
    );

    expect(result.monthlyEmi.round(), 16089);
    expect(result.totalInterest.round(), 351483);
    expect(result.totalPayable.round(), 1351483);
    expect(result.exceedsSalaryGuardrail, isFalse);
  });

  test('zero interest splits the amount over the payments', () {
    final result = calculator.calculate(
      amount: 300000,
      annualRatePercent: 0,
      years: 3,
      monthlySalary: 65000,
    );

    expect(result.monthlyEmi, closeTo(300000 / 36, 0.001));
    expect(result.totalInterest, closeTo(0, 0.001));
    expect(result.totalPayable, closeTo(300000, 0.001));
  });

  test('zero and negative inputs clamp instead of crashing', () {
    final result = calculator.calculate(
      amount: 0,
      annualRatePercent: -5,
      years: 0,
      monthlySalary: 65000,
    );

    expect(result.amount, EmiCalculator.minAmount);
    expect(result.annualRatePercent, 0);
    expect(result.years, EmiCalculator.minYears);
    expect(result.monthlyEmi, greaterThan(0));
  });
}
