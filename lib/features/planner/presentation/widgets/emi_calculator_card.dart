import 'package:flutter/material.dart';

import '../../../../core/format/app_format.dart';
import '../../domain/entities/emi_result.dart';
import '../../domain/services/emi_calculator.dart';

/// Called with the new slider values whenever one of them moves.
typedef EmiInputChanged = void Function({
  required double amount,
  required double annualRatePercent,
  required int years,
});

/// EMI calculator: loan amount, interest rate and tenure sliders with
/// the monthly EMI, total interest and total payable updating live.
class EmiCalculatorCard extends StatelessWidget {
  const EmiCalculatorCard({
    required this.result,
    required this.onChanged,
    super.key,
  });

  /// The current calculation, inputs included.
  final EmiResult result;

  /// Called with the new slider values whenever one of them moves.
  final EmiInputChanged onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'EMI calculator',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            _SliderRow(
              label: 'Loan amount',
              valueLabel: formatRupees(result.amount),
              slider: Slider(
                value: result.amount,
                min: EmiCalculator.minAmount,
                max: EmiCalculator.maxAmount,
                divisions: 245,
                onChanged: (value) => onChanged(
                  amount: value,
                  annualRatePercent: result.annualRatePercent,
                  years: result.years,
                ),
              ),
            ),
            _SliderRow(
              label: 'Interest rate',
              valueLabel:
                  '${result.annualRatePercent.toStringAsFixed(1)}% a year',
              slider: Slider(
                value: result.annualRatePercent,
                min: EmiCalculator.minRatePercent,
                max: EmiCalculator.maxRatePercent,
                divisions: 150,
                onChanged: (value) => onChanged(
                  amount: result.amount,
                  annualRatePercent: value,
                  years: result.years,
                ),
              ),
            ),
            _SliderRow(
              label: 'Tenure',
              valueLabel:
                  result.years == 1 ? '1 year' : '${result.years} years',
              slider: Slider(
                value: result.years.toDouble(),
                min: EmiCalculator.minYears.toDouble(),
                max: EmiCalculator.maxYears.toDouble(),
                divisions: 14,
                onChanged: (value) => onChanged(
                  amount: result.amount,
                  annualRatePercent: result.annualRatePercent,
                  years: value.round(),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text('Monthly EMI'),
            Text(
              formatRupees(result.monthlyEmi),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            _ResultRow(
              label: 'Total interest',
              value: formatRupees(result.totalInterest),
            ),
            _ResultRow(
              label: 'Total payable',
              value: formatRupees(result.totalPayable),
            ),
            const SizedBox(height: 8),
            Text(
              '${formatShare(result.salaryShare)} of the demo monthly salary',
            ),
            if (result.exceedsSalaryGuardrail) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.warning_amber,
                    color: Colors.orange.shade800,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'This EMI is more than 40% of the demo monthly salary',
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Text(
              'Estimate only — actual EMI depends on the lender\'s terms.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// One slider with its label and current value above it.
class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.valueLabel,
    required this.slider,
  });

  final String label;
  final String valueLabel;
  final Slider slider;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(
              valueLabel,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ],
        ),
        slider,
      ],
    );
  }
}

/// One result figure: label on the left, amount on the right.
class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value),
        ],
      ),
    );
  }
}
