import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import '../../core/format.dart';
import '../../core/json.dart';
import '../alerts/alert_models.dart';
import '../analytics/analytics_models.dart';
import '../appliances/appliance_models.dart';
import '../bill/bill_models.dart';
import 'dashboard_model.dart';

/// Everything the Home screen shows (04.1).
class HomeData {
  HomeData({
    required this.dashboard,
    required this.bill,
    required this.budgetJd,
    this.week,
    this.appliances,
  });

  final Dashboard dashboard;

  /// The current bill, for the tier bar. null when no tariff is in force (409 NO_ACTIVE_TARIFF).
  final BillEstimate? bill;

  /// From the active BUDGET_JD rule; null hides the budget card (the dashboard has no budget).
  final double? budgetJd;

  /// The last 7 days, today included. null hides the card (it is extra, not needed for Home).
  final ChartData? week;

  /// For the "uses the most" card. null hides the card.
  final List<Appliance>? appliances;
}

class HomeState {
  const HomeState({this.loading = true, this.data, this.error});

  final bool loading;
  final HomeData? data;
  final Object? error;
}

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._api, this.meterId) : super(const HomeState());

  final ApiClient _api;
  final int meterId;

  Future<void> load() async {
    emit(HomeState(loading: true, data: state.data));
    try {
      final base = '/api/meters/$meterId';
      final today = DateTime.now();
      final results = await Future.wait([
        _api.get('$base/dashboard'),
        _currentBill(base),
        _api.get('$base/alert-rules'),
        // Extras: an error here hides the card, not the whole Home.
        _orNull(() => _api.get('$base/analytics/chart', query: {
              'granularity': 'daily',
              'from': apiDate(today.subtract(const Duration(days: 6))),
              'to': apiDate(today),
            })),
        _orNull(() => _api.get('$base/appliances')),
      ]);

      double? budget;
      for (final r in asList(results[2], AlertRule.fromJson)) {
        if (r.ruleType == 'BUDGET_JD' && r.isActive) budget = r.thresholdValue;
      }

      emit(HomeState(
        loading: false,
        data: HomeData(
          dashboard: Dashboard.fromJson(results[0]),
          bill: results[1] == null ? null : BillEstimate.fromJson(results[1]),
          budgetJd: budget,
          week: results[3] == null ? null : ChartData.fromJson(results[3]),
          appliances: results[4] == null ? null : asList(results[4], Appliance.fromJson),
        ),
      ));
    } catch (e) {
      emit(HomeState(loading: false, error: e));
    }
  }

  /// No tariff in force → null; Home then shows "The bill cannot be calculated yet".
  Future<dynamic> _currentBill(String base) async {
    try {
      return await _api.get('$base/bill/current');
    } on ApiError catch (e) {
      if (e.code == 'NO_ACTIVE_TARIFF') return null;
      rethrow;
    }
  }

  static Future<dynamic> _orNull(Future<dynamic> Function() call) async {
    try {
      return await call();
    } catch (_) {
      return null;
    }
  }
}

/// True when [d] is today in the phone's time (Jordan time for our users).
bool isToday(DateTime d) => sameDay(d, DateTime.now());
