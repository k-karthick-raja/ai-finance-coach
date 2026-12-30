import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/router/app_router.dart';
import '../core/theme/app_theme.dart';
import '../features/expenses/data/repositories/local_expense_repository.dart';
import '../features/expenses/domain/repositories/expense_repository.dart';

/// Root widget of the AI Finance Coach.
class AiFinanceCoachApp extends StatelessWidget {
  const AiFinanceCoachApp({super.key, this.repository});

  /// Where transactions come from. Defaults to the on-device store;
  /// tests pass the demo repository so they never touch platform
  /// storage, which never answers inside a widget test.
  final ExpenseRepository? repository;

  @override
  Widget build(BuildContext context) {
    // One repository for the whole app, so every screen reads the same
    // transactions the user saved on this device.
    final repository = this.repository ?? LocalExpenseRepository();
    return RepositoryProvider<ExpenseRepository>.value(
      value: repository,
      child: MaterialApp(
        title: 'AI Finance Coach',
        theme: AppTheme.light,
        onGenerateRoute: AppRouter.withRepository(repository),
        initialRoute: AppRouter.dashboard,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
