import 'dart:math' as math;

import '../entities/emi_result.dart';

/// EMI maths on demo figures: the standard amortisation formula.
///
/// `EMI = P × r × (1+r)^n ÷ ((1+r)^n − 1)`, where `P` is the loan
/// amount, `r` is the monthly rate (annual rate ÷ 1200) and `n` is the
/// number of monthly payments. The result is deterministic — the same
/// inputs always give the same EMI, and no model touches the numbers.
class EmiCalculator {
  const EmiCalculator();

  /// Smallest loan amount the calculator offers, in rupees.
  static const double minAmount = 50000;

  /// Largest loan amount the calculator offers, in rupees.
  static const double maxAmount = 2500000;

  /// Loan amount shown when the screen opens, in rupees.
  static const double defaultAmount = 500000;

  /// Smallest interest rate the slider offers, in percent a year.
  static const double minRatePercent = 5;

  /// Largest interest rate the calculator offers, in percent a year.
  static const double maxRatePercent = 20;

  /// Interest rate shown when the screen opens, in percent a year.
  static const double defaultRatePercent = 11;

  /// Shortest tenure the calculator offers, in years.
  static const int minYears = 1;

  /// Longest tenure the calculator offers, in years.
  static const int maxYears = 15;

  /// Tenure shown when the screen opens, in years.
  static const int defaultYears = 5;

  /// An EMI above this share of the monthly salary raises a warning.
  static const double salaryGuardrailShare = 0.4;

  /// Works out the EMI for one loan against the demo monthly salary.
  ///
  /// Inputs are clamped to the ranges above, so zero or negative values
  /// can never crash or produce a negative EMI. A zero interest rate is
  /// allowed and simply splits the amount over the payments.
  EmiResult calculate({
    required double amount,
    required double annualRatePercent,
    required int years,
    required double monthlySalary,
  }) {
    final clampedAmount = amount.clamp(minAmount, maxAmount).toDouble();
    final clampedRate = annualRatePercent.clamp(0, maxRatePercent).toDouble();
    final clampedYears = years.clamp(minYears, maxYears).toInt();
    final payments = clampedYears * 12;
    final monthlyRate = clampedRate / 1200;

    final double monthlyEmi;
    if (monthlyRate == 0) {
      monthlyEmi = clampedAmount / payments;
    } else {
      final growth = math.pow(1 + monthlyRate, payments).toDouble();
      monthlyEmi = clampedAmount * monthlyRate * growth / (growth - 1);
    }

    final totalPayable = monthlyEmi * payments;
    final salaryShare = monthlySalary > 0 ? monthlyEmi / monthlySalary : 0.0;

    return EmiResult(
      amount: clampedAmount,
      annualRatePercent: clampedRate,
      years: clampedYears,
      monthlyEmi: monthlyEmi,
      totalInterest: totalPayable - clampedAmount,
      totalPayable: totalPayable,
      salaryShare: salaryShare,
      exceedsSalaryGuardrail: salaryShare > salaryGuardrailShare,
    );
  }
}
