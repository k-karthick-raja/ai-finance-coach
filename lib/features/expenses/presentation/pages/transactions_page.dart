import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/transaction.dart';
import '../../domain/repositories/expense_repository.dart';
import '../cubit/transactions_cubit.dart';
import '../cubit/transactions_state.dart';
import '../transactions_format.dart';
import '../widgets/transaction_row.dart';
import 'transaction_form_page.dart';

/// Full transactions list: every transaction, newest first, with filter
/// chips by category and a summary line that follows the filter.
///
/// The + button adds a transaction and tapping a row edits it. Saved
/// entries are kept on the device, so they are still here next launch.
class TransactionsPage extends StatelessWidget {
  const TransactionsPage({required this.repository, super.key});

  final ExpenseRepository repository;

  /// Filter chips in this order: All first, then the categories present
  /// in the demo data.
  static const _filterOrder = <ExpenseCategory?>[
    null,
    ExpenseCategory.salary,
    ExpenseCategory.rent,
    ExpenseCategory.groceries,
    ExpenseCategory.food,
    ExpenseCategory.transport,
    ExpenseCategory.utilities,
    ExpenseCategory.entertainment,
    ExpenseCategory.shopping,
    ExpenseCategory.other,
  ];

  Future<void> _openForm(
    BuildContext context, {
    Transaction? existing,
  }) async {
    final cubit = context.read<TransactionsCubit>();
    final saved = await Navigator.of(context).push<Transaction>(
      MaterialPageRoute(
        builder: (_) => TransactionFormPage(existing: existing),
      ),
    );
    if (saved != null) {
      await cubit.save(saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TransactionsCubit(repository)..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Transactions')),
        floatingActionButton: Builder(
          builder: (context) => FloatingActionButton(
            onPressed: () => _openForm(context),
            tooltip: 'Add transaction',
            child: const Icon(Icons.add),
          ),
        ),
        body: BlocBuilder<TransactionsCubit, TransactionsState>(
          builder: (context, state) {
            switch (state.status) {
              case TransactionsStatus.loading:
                return const Center(child: CircularProgressIndicator());
              case TransactionsStatus.error:
                return const Center(
                  child: Text('Could not load transactions.'),
                );
              case TransactionsStatus.loaded:
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: _filterOrder.map((category) {
                          final label = category == null
                              ? 'All'
                              : categoryLabel(category);
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(
                                '$label · ${state.countFor(category)}',
                              ),
                              selected: state.selectedCategory == category,
                              onSelected: (_) => context
                                  .read<TransactionsCubit>()
                                  .selectFilter(category),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        state.summaryLine,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        itemCount: state.visible.length,
                        itemBuilder: (context, index) =>
                            TransactionRow(
                              transaction: state.visible[index],
                              onTap: () => _openForm(
                                context,
                                existing: state.visible[index],
                              ),
                            ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: Text('Saved on this device. Tap a row to edit it.'),
                      ),
                    ),
                  ],
                );
            }
          },
        ),
      ),
    );
  }
}
