import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../expenses/domain/repositories/expense_repository.dart';
import '../cubit/dashboard_cubit.dart';
import '../cubit/dashboard_state.dart';
import '../widgets/alerts_summary.dart';
import '../widgets/coach_summary.dart';
import '../widgets/balance_card.dart';
import '../widgets/planner_summary.dart';
import '../widgets/recent_transactions.dart';
import '../widgets/spending_summary.dart';
import '../widgets/upcoming_bills.dart';

/// Home screen: balance, this-month spending, upcoming bills and recent
/// transactions, all read from the demo data through [ExpenseRepository].
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DashboardCubit(context.read<ExpenseRepository>())
        ..loadDashboard(),
      child: const _DashboardView(),
    );
  }
}

/// The dashboard itself, with quick actions that jump to each section.
class _DashboardView extends StatefulWidget {
  const _DashboardView();

  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView> {
  final _spendingKey = GlobalKey();
  final _billsKey = GlobalKey();
  final _transactionsKey = GlobalKey();

  void _scrollTo(GlobalKey key) {
    final section = key.currentContext;
    if (section != null) {
      Scrollable.ensureVisible(
        section,
        duration: const Duration(milliseconds: 300),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Finance Coach')),
      body: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is DashboardError) {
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
                          context.read<DashboardCubit>().loadDashboard(),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }
          final loaded = state as DashboardLoaded;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BalanceCard(
                  accounts: loaded.accounts,
                  totalBalance: loaded.totalBalance,
                ),
                const SizedBox(height: 16),
                AlertsSummary(
                  attentionCount: loaded.alertAttentionCount,
                  topAlertTitle: loaded.topAlertTitle,
                ),
                const SizedBox(height: 16),
                PlannerSummary(
                  billsDueTotal: loaded.plannerBillsDueTotal,
                  lastDueDate: loaded.plannerLastDueDate,
                ),
                const SizedBox(height: 16),
                CoachSummary(
                  tipCount: loaded.coachTipCount,
                  topTipTitle: loaded.topCoachTipTitle,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _QuickAction(
                      icon: Icons.pie_chart,
                      label: 'Spending',
                      onTap: () => _scrollTo(_spendingKey),
                    ),
                    const SizedBox(width: 8),
                    _QuickAction(
                      icon: Icons.receipt_long,
                      label: 'Bills',
                      onTap: () => _scrollTo(_billsKey),
                    ),
                    const SizedBox(width: 8),
                    _QuickAction(
                      icon: Icons.list,
                      label: 'Transactions',
                      onTap: () => _scrollTo(_transactionsKey),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SpendingSummary(
                  key: _spendingKey,
                  summaryMonth: loaded.summaryMonth,
                  monthIncome: loaded.monthIncome,
                  monthExpense: loaded.monthExpense,
                  topCategories: loaded.topCategories,
                ),
                const SizedBox(height: 16),
                UpcomingBills(
                  key: _billsKey,
                  unpaidBills: loaded.unpaidBills,
                  unpaidBillsTotal: loaded.unpaidBillsTotal,
                  paidBills: loaded.paidBills,
                ),
                const SizedBox(height: 16),
                RecentTransactions(
                  key: _transactionsKey,
                  transactions: loaded.recentTransactions,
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
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
