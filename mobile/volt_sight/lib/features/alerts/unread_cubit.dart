import 'package:flutter_bloc/flutter_bloc.dart';

import 'alerts_api.dart';

/// The number on the Alerts tab. Refreshed when the app comes back, when a tab is chosen,
/// and after notifications are read. Errors keep the last number (it is only a badge).
class UnreadCubit extends Cubit<int> {
  UnreadCubit(this._api) : super(0);
  final AlertsApi _api;

  Future<void> refresh() async {
    try {
      final n = await _api.unreadCount();
      if (!isClosed) emit(n);
    } catch (_) {}
  }
}
