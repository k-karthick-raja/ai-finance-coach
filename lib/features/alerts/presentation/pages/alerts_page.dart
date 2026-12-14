import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/app_format.dart';
import '../../../expenses/domain/repositories/expense_repository.dart';
import '../cubit/alerts_cubit.dart';
import '../cubit/alerts_state.dart';
import '../widgets/alert_card.dart';

/// Low-balance alerts: rule-based checks that warn before a
/// low-balance moment, each with the figures and rule behind it.
class AlertsPage extends StatelessWidget {
  const AlertsPage({required this.repository, super.key});

  final ExpenseRepository repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AlertsCubit(repository)..loadAlerts(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Alerts')),
        body: BlocBuilder<AlertsCubit, AlertsState>(
          builder: (context, state) {
            if (state is AlertsLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is AlertsError) {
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
                            context.read<AlertsCubit>().loadAlerts(),
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              );
            }
            final summary = (state as AlertsLoaded).summary;
            final attention = summary.attentionCount;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            attention == 0
                                ? 'No low-balance warnings'
                                : '$attention '
                                    '${attention == 1 ? 'thing needs' : 'things need'} '
                                    'attention',
                            style:
                                Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Projected balance after bills: '
                            '${formatRupees(summary.projectedBalance)}',
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Based on demo data as of '
                            '${formatDayMonth(summary.asOf)} '
                            '${summary.asOf.year}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (var i = 0; i < summary.alerts.length; i++) ...[
                    if (i > 0) const SizedBox(height: 16),
                    AlertCard(alert: summary.alerts[i]),
                  ],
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
