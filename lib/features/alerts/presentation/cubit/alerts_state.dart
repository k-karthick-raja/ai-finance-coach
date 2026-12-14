import '../../domain/entities/finance_alert.dart';

/// States for the low-balance alerts screen.
abstract class AlertsState {
  const AlertsState();
}

/// Still reading the demo data.
class AlertsLoading extends AlertsState {
  const AlertsLoading();
}

/// Demo data loaded, checks already worked out.
class AlertsLoaded extends AlertsState {
  const AlertsLoaded({required this.summary});

  /// The low-balance check results.
  final FinanceAlertSummary summary;
}

/// The demo data could not be read.
class AlertsError extends AlertsState {
  const AlertsError(this.message);

  final String message;
}
