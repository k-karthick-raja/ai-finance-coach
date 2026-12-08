import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/app_format.dart';
import '../../../expenses/domain/repositories/expense_repository.dart';
import '../cubit/insights_cubit.dart';
import '../cubit/insights_state.dart';
import '../widgets/category_breakdown.dart';

/// Spending insights: the latest month's spending broken down by
/// category, biggest first, with each category's share of the month.
class InsightsPage extends StatelessWidget {
  const InsightsPage({required this.repository, super.key});

  final ExpenseRepository repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InsightsCubit(repository)..loadInsights(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Spending insights')),
        body: BlocBuilder<InsightsCubit, InsightsState>(
          builder: (context, state) {
            if (state is InsightsLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is InsightsError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.message, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () =>
                            context.read<InsightsCubit>().loadInsights(),
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              );
            }
            final loaded = state as InsightsLoaded;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${formatMonthYear(loaded.summaryMonth)} spending',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formatRupees(loaded.monthExpense),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text('of ${formatRupees(loaded.monthIncome)} in'),
                  Text(
                    '${formatShare(loaded.monthExpense / loaded.monthIncome)} of the month\'s income',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          for (var i = 0;
                              i < loaded.categories.length;
                              i++) ...[
                            if (i > 0) const SizedBox(height: 16),
                            CategoryBreakdownRow(
                              breakdown: loaded.categories[i],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Demo data only — no real money.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
