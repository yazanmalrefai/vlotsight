import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import '../../core/format.dart';
import '../../core/json.dart';
import '../alerts/alert_models.dart';
import '../bill/bill_models.dart';
import '../readings/reading_models.dart';

/// Everything the Home screen shows. The `/dashboard` endpoint is still a draft,
/// so it is put together from 5 existing endpoints (screen spec 04.1).
class HomeData {
  HomeData({
    required this.bill,
    required this.forecast,
    required this.latestDay,
    required this.lastMonth,
    required this.budgetJd,
  });

  final BillEstimate bill;

  /// null when there is not enough data yet (422 NOT_ENOUGH_DATA).
  final Forecast? forecast;

  /// The newest day with use this month (today if there is one).
  final DailyKwh? latestDay;

  /// Last month's bill, if there is one.
  final BillListItem? lastMonth;

  /// From the active BUDGET_JD rule; null hides the budget card.
  final double? budgetJd;
}

class HomeState {
  const HomeState({this.loading = true, this.data, this.error, this.noTariff = false});

  final bool loading;
  final HomeData? data;
  final Object? error;

  /// 409 NO_ACTIVE_TARIFF: the bill cannot be calculated yet (screen 10.3).
  final bool noTariff;
}

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._api, this.meterId) : super(const HomeState());

  final ApiClient _api;
  final int meterId;

  Future<void> load() async {
    emit(HomeState(loading: true, data: state.data));
    try {
      final now = DateTime.now();
      final lastMonthStart = DateTime(now.year, now.month - 1);
      final base = '/api/meters/$meterId';

      final results = await Future.wait([
        _api.get('$base/bill/current'),
        _forecast(base),
        _api.get('$base/consumption/daily'),
        _api.get('$base/bills', query: {'year': lastMonthStart.year}),
        _api.get('$base/alert-rules'),
      ]);

      final bill = BillEstimate.fromJson(results[0]);
      final forecast = results[1] == null ? null : Forecast.fromJson(results[1]);
      final days = asList(results[2], DailyKwh.fromJson);
      final bills = asList(results[3], BillListItem.fromJson);
      final rules = asList(results[4], AlertRule.fromJson);

      BillListItem? lastMonth;
      for (final b in bills) {
        if (b.periodStart.year == lastMonthStart.year && b.periodStart.month == lastMonthStart.month) {
          lastMonth = b;
        }
      }
      double? budget;
      for (final r in rules) {
        if (r.ruleType == 'BUDGET_JD' && r.isActive) budget = r.thresholdValue;
      }

      emit(HomeState(
        loading: false,
        data: HomeData(
          bill: bill,
          forecast: forecast,
          latestDay: days.isEmpty ? null : days.last,
          lastMonth: lastMonth,
          budgetJd: budget,
        ),
      ));
    } on ApiError catch (e) {
      emit(HomeState(loading: false, error: e, noTariff: e.code == 'NO_ACTIVE_TARIFF'));
    } catch (e) {
      emit(HomeState(loading: false, error: e));
    }
  }

  /// The forecast is optional: not enough data → null instead of an error.
  Future<dynamic> _forecast(String base) async {
    try {
      return await _api.get('$base/forecast');
    } on ApiError catch (e) {
      if (e.code == 'NOT_ENOUGH_DATA' || e.status == 422) return null;
      rethrow;
    }
  }
}

/// True when [d] is today in the phone's time (Jordan time for our users).
bool isToday(DateTime d) => sameDay(d, DateTime.now());
