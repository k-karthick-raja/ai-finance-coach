import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/app_format.dart';
import '../../../expenses/domain/repositories/expense_repository.dart';
import '../cubit/planner_cubit.dart';
import '../cubit/planner_state.dart';
import '../widgets/bill_plan_card.dart';
import '../widgets/emi_calculator_card.dart';

/// EMI & bill planner: check an EMI before borrowing, and see the
/// upcoming bills with whether the spending account can cover them.
class PlannerPage extends StatelessWidget {
  const PlannerPage({required this.repository, super.key});

  final ExpenseRepository repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PlannerCubit(repository)..loadPlanner(),
      child: Scaffold(
        appBar: AppBar(title: const Text('EMI & bill planner')),
        body: BlocBuilder<PlannerCubit, PlannerState>(
          builder: (context, state) {
            if (state is PlannerLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is PlannerError) {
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
                            context.read<PlannerCubit>().loadPlanner(),
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              );
            }
            final loaded = state as PlannerLoaded;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Based on demo data as of '
                    '${formatDayMonth(loaded.billPlan.asOf)} '
                    '${loaded.billPlan.asOf.year}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  EmiCalculatorCard(
                    result: loaded.emi,
                    onChanged: ({
                      required amount,
                      required annualRatePercent,
                      required years,
                    }) =>
                        context.read<PlannerCubit>().updateEmi(
                              amount: amount,
                              annualRatePercent: annualRatePercent,
                              years: years,
                            ),
                  ),
                  const SizedBox(height: 16),
                  BillPlanCard(plan: loaded.billPlan),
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
