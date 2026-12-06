import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/router/app_router.dart';
import '../core/theme/app_theme.dart';
import '../features/expenses/data/repositories/demo_expense_repository.dart';
import '../features/expenses/domain/repositories/expense_repository.dart';

/// Root widget of the AI Finance Coach.
class AiFinanceCoachApp extends StatelessWidget {
  const AiFinanceCoachApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<ExpenseRepository>(
      create: (_) => DemoExpenseRepository(),
      child: MaterialApp(
        title: 'AI Finance Coach',
        theme: AppTheme.light,
        onGenerateRoute: AppRouter.onGenerateRoute,
        initialRoute: AppRouter.dashboard,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
