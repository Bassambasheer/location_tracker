import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/battery_entity.dart';
import '../../domain/usecases/get_battery_level_usecase.dart';
import '../../../../core/constants/app_constants.dart';

part 'battery_event.dart';
part 'battery_state.dart';

class BatteryBloc extends Bloc<BatteryEvent, BatteryState> {
  BatteryBloc(this._getBatteryLevelUseCase) : super(BatteryInitial()) {
    on<FetchBatteryLevel>(_onFetchBatteryLevel);
    on<StartBatteryPolling>(_onStartBatteryPolling);
    on<StopBatteryPolling>(_onStopBatteryPolling);
  }

  final GetBatteryLevelUseCase _getBatteryLevelUseCase;
  Timer? _pollingTimer;

  Future<void> _onFetchBatteryLevel(
    FetchBatteryLevel event,
    Emitter<BatteryState> emit,
  ) async {
    try {
      final entity = await _getBatteryLevelUseCase();
      emit(BatteryLoaded(entity));
    } catch (e) {
      emit(BatteryError(e.toString()));
    }
  }

  void _onStartBatteryPolling(
    StartBatteryPolling event,
    Emitter<BatteryState> emit,
  ) {
    add(FetchBatteryLevel());
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(
      const Duration(seconds: AppConstants.batteryPollIntervalSeconds),
      (_) => add(FetchBatteryLevel()),
    );
  }

  void _onStopBatteryPolling(
    StopBatteryPolling event,
    Emitter<BatteryState> emit,
  ) {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  @override
  Future<void> close() {
    _pollingTimer?.cancel();
    return super.close();
  }
}
