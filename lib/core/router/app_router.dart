import 'package:flutter/material.dart';

import '../../features/alerts/presentation/pages/alerts_page.dart';
import '../../features/coach/presentation/pages/coach_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/expenses/domain/repositories/expense_repository.dart';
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

  /// Routes wired to the app's one shared [repository], so a transaction
  /// saved on one screen is the same data every other screen reads.
  static Route<dynamic> Function(RouteSettings) withRepository(
    ExpenseRepository repository,
  ) {
    return (settings) => _onGenerateRoute(settings, repository);
  }

  static Route<dynamic> _onGenerateRoute(
    RouteSettings settings,
    ExpenseRepository repository,
  ) {
    switch (settings.name) {
      case dashboard:
        return MaterialPageRoute<void>(
          builder: (_) => const DashboardPage(),
          settings: settings,
        );
      case coach:
        return MaterialPageRoute<void>(
          builder: (_) => CoachPage(repository: repository),
          settings: settings,
        );
      case transactions:
        return MaterialPageRoute<void>(
          builder: (_) => TransactionsPage(repository: repository),
          settings: settings,
        );
      case insights:
        return MaterialPageRoute<void>(
          builder: (_) => InsightsPage(repository: repository),
          settings: settings,
        );
      case alerts:
        return MaterialPageRoute<void>(
          builder: (_) => AlertsPage(repository: repository),
          settings: settings,
        );
      case planner:
        return MaterialPageRoute<void>(
          builder: (_) => PlannerPage(repository: repository),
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
