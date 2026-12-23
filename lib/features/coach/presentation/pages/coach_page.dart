import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/app_format.dart';
import '../../../expenses/domain/repositories/expense_repository.dart';
import '../../data/gemini_tip_explainer.dart';
import '../cubit/coach_cubit.dart';
import '../cubit/coach_state.dart';
import '../widgets/tip_card.dart';

/// Coach tips: at most three rule-based tips from the demo data, each
/// with the exact figure behind it and one clear action.
class CoachPage extends StatelessWidget {
  const CoachPage({required this.repository, super.key});

  final ExpenseRepository repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          CoachCubit(repository, explainer: GeminiTipExplainer())
            ..loadTips(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Coach')),
        body: BlocBuilder<CoachCubit, CoachState>(
          builder: (context, state) {
            if (state is CoachLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is CoachError) {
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
                            context.read<CoachCubit>().loadTips(),
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              );
            }
            final loaded = state as CoachLoaded;
            final summary = loaded.summary;
            final count = summary.tips.length;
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
                            count == 1
                                ? '1 tip for you'
                                : '$count tips for you',
                            style:
                                Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Worked out from your demo spending — '
                            'the figures behind each tip are shown '
                            'with it.',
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
                  for (var i = 0; i < summary.tips.length; i++) ...[
                    if (i > 0) const SizedBox(height: 16),
                    TipCard(
                      tip: summary.tips[i],
                      explanation: i < loaded.explanations.length
                          ? loaded.explanations[i]
                          : null,
                    ),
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
