import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/storage.dart';
import 'meter_models.dart';
import 'meters_api.dart';

class MetersState {
  const MetersState({this.loading = true, this.meters = const [], this.selectedId, this.error});

  final bool loading;
  final List<Meter> meters;
  final int? selectedId;
  final Object? error;

  Meter? get selected {
    for (final m in meters) {
      if (m.meterId == selectedId) return m;
    }
    return meters.isEmpty ? null : meters.first;
  }
}

/// The user's meters and which one is selected (remembered on the phone).
class MetersCubit extends Cubit<MetersState> {
  MetersCubit(this._api, this._storage) : super(const MetersState());

  final MetersApi _api;
  final AppStorage _storage;

  /// Loads from scratch (after login), so another account's meters never show.
  Future<void> load() async {
    emit(const MetersState());
    try {
      final meters = await _api.meters();
      var selected = await _storage.readSelectedMeter();
      if (!meters.any((m) => m.meterId == selected)) {
        selected = meters.isEmpty ? null : meters.first.meterId;
      }
      emit(MetersState(loading: false, meters: meters, selectedId: selected));
    } catch (e) {
      emit(MetersState(loading: false, meters: state.meters, selectedId: state.selectedId, error: e));
    }
  }

  /// Quietly re-reads the list (e.g. after a new reading changes `lastReading`).
  Future<void> refresh() async {
    try {
      final meters = await _api.meters();
      emit(MetersState(loading: false, meters: meters, selectedId: state.selectedId));
    } catch (_) {}
  }

  Future<void> select(int meterId) async {
    await _storage.saveSelectedMeter(meterId);
    emit(MetersState(loading: false, meters: state.meters, selectedId: meterId));
  }

  /// A new meter becomes the selected one.
  Future<void> added(Meter meter) async {
    await _storage.saveSelectedMeter(meter.meterId);
    emit(MetersState(loading: false, meters: [...state.meters, meter], selectedId: meter.meterId));
  }

  void updated(Meter meter) => emit(MetersState(
        loading: false,
        meters: [for (final m in state.meters) m.meterId == meter.meterId ? meter : m],
        selectedId: state.selectedId,
      ));

  void removed(int meterId) {
    final meters = state.meters.where((m) => m.meterId != meterId).toList();
    final selected = state.selectedId == meterId
        ? (meters.isEmpty ? null : meters.first.meterId)
        : state.selectedId;
    if (selected != null) _storage.saveSelectedMeter(selected);
    emit(MetersState(loading: false, meters: meters, selectedId: selected));
  }
}
