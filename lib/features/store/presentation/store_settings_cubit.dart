import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/store_settings.dart';

/// App-wide live store settings (delivery pricing, announcement, hero text…).
class StoreSettingsCubit extends Cubit<StoreSettings> {
  StoreSettingsCubit(this._repo) : super(const StoreSettings()) {
    _sub = _repo.watch().listen(emit, onError: (_) {});
  }

  final StoreSettingsRepository _repo;
  late final StreamSubscription<StoreSettings> _sub;

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
