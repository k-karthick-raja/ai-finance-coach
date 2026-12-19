/// The result of one EMI calculation, inputs included.
///
/// Amounts are in rupees and come from the standard amortisation
/// formula on demo figures. Nothing here is a real loan.
class EmiResult {
  const EmiResult({
    required this.amount,
    required this.annualRatePercent,
    required this.years,
    required this.monthlyEmi,
    required this.totalInterest,
    required this.totalPayable,
    required this.salaryShare,
    required this.exceedsSalaryGuardrail,
  });

  /// Loan amount in rupees, after clamping to the slider range.
  final double amount;

  /// Interest rate in percent a year, after clamping.
  final double annualRatePercent;

  /// Tenure in years, after clamping to the slider range.
  final int years;

  /// Monthly EMI in rupees.
  final double monthlyEmi;

  /// Total interest over the full tenure, in rupees.
  final double totalInterest;

  /// Amount plus interest over the full tenure, in rupees.
  final double totalPayable;

  /// [monthlyEmi] as a share of the demo monthly salary, e.g. `0.167`.
  final double salaryShare;

  /// True when the EMI crosses the salary guardrail share.
  final bool exceedsSalaryGuardrail;
}
