import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/storage.dart';

/// The app language: `ar` (default, as in the API) or `en`.
class LocaleCubit extends Cubit<String> {
  LocaleCubit(this._storage) : super('ar');

  final AppStorage _storage;

  Future<void> load() async => emit(await _storage.readLanguage() ?? 'ar');

  Future<void> set(String language) async {
    if (language != 'ar' && language != 'en') return;
    await _storage.saveLanguage(language);
    emit(language);
  }
}
