import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/location_entity.dart';
import '../../domain/usecases/tracking_usecases.dart';

part 'tracking_event.dart';
part 'tracking_state.dart';

class TrackingBloc extends Bloc<TrackingEvent, TrackingState> {
  TrackingBloc({
    required StartTrackingUseCase startTrackingUseCase,
    required StopTrackingUseCase stopTrackingUseCase,
    required GetLocationsUseCase getLocationsUseCase,
    required WatchLocationStreamUseCase watchLocationStreamUseCase,
  })  : _startTracking = startTrackingUseCase,
        _stopTracking = stopTrackingUseCase,
        _getLocations = getLocationsUseCase,
        _watchStream = watchLocationStreamUseCase,
        super(TrackingInitial()) {
    on<StartTracking>(_onStartTracking);
    on<StopTracking>(_onStopTracking);
    on<LocationReceived>(_onLocationReceived);
    on<LoadLocations>(_onLoadLocations);
  }

  final StartTrackingUseCase _startTracking;
  final StopTrackingUseCase _stopTracking;
  final GetLocationsUseCase _getLocations;
  final WatchLocationStreamUseCase _watchStream;
  StreamSubscription<LocationEntity>? _locationSubscription;

  Future<void> _onStartTracking(
    StartTracking event,
    Emitter<TrackingState> emit,
  ) async {
    try {
      final sessionId = DateTime.now().millisecondsSinceEpoch.toString();
      await _startTracking(sessionId);

      _locationSubscription?.cancel();
      _locationSubscription = _watchStream().listen(
        (location) => add(LocationReceived(location)),
      );

      emit(TrackingInProgress(
        currentLocation: null,
        sessionId: sessionId,
      ));
    } catch (e) {
      emit(TrackingError(e.toString()));
    }
  }

  Future<void> _onStopTracking(
    StopTracking event,
    Emitter<TrackingState> emit,
  ) async {
    await _stopTracking();
    _locationSubscription?.cancel();
    _locationSubscription = null;
    emit(TrackingStopped());
  }

  void _onLocationReceived(
    LocationReceived event,
    Emitter<TrackingState> emit,
  ) {
    final current = state;
    if (current is TrackingInProgress) {
      emit(current.copyWith(currentLocation: event.location));
    }
  }

  Future<void> _onLoadLocations(
    LoadLocations event,
    Emitter<TrackingState> emit,
  ) async {
    emit(LocationsLoading());
    try {
      final locations = await _getLocations();
      emit(LocationsLoaded(locations));
    } catch (e) {
      emit(TrackingError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _locationSubscription?.cancel();
    return super.close();
  }
}
