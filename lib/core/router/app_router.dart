import 'package:flutter/material.dart';

import '../../features/alerts/presentation/pages/alerts_page.dart';
import '../../features/coach/presentation/pages/coach_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/expenses/data/repositories/demo_expense_repository.dart';
import '../../features/expenses/presentation/pages/transactions_page.dart';
import '../../features/insights/presentation/pages/insights_page.dart';
import '../../features/planner/presentation/pages/planner_page.dart';

/// Named routes for the app.
///
/// New screens are added here as their feature PRs land.
abstract final class AppRouter {
  static const String dashboard = '/';
  static const String coach = '/coach';
  static const String transactions = '/transactions';
  static const String insights = '/insights';
  static const String alerts = '/alerts';
  static const String planner = '/planner';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case dashboard:
        return MaterialPageRoute<void>(
          builder: (_) => const DashboardPage(),
          settings: settings,
        );
      case coach:
        return MaterialPageRoute<void>(
          builder: (_) => CoachPage(repository: DemoExpenseRepository()),
          settings: settings,
        );
      case transactions:
        return MaterialPageRoute<void>(
          builder: (_) => TransactionsPage(repository: DemoExpenseRepository()),
          settings: settings,
        );
      case insights:
        return MaterialPageRoute<void>(
          builder: (_) => InsightsPage(repository: DemoExpenseRepository()),
          settings: settings,
        );
      case alerts:
        return MaterialPageRoute<void>(
          builder: (_) => AlertsPage(repository: DemoExpenseRepository()),
          settings: settings,
        );
      case planner:
        return MaterialPageRoute<void>(
          builder: (_) => PlannerPage(repository: DemoExpenseRepository()),
          settings: settings,
        );
      default:
        return MaterialPageRoute<void>(
          builder: (_) => const DashboardPage(),
          settings: settings,
        );
    }
  }
}
