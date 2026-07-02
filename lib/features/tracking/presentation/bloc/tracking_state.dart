part of 'tracking_bloc.dart';

sealed class TrackingState extends Equatable {
  const TrackingState();

  @override
  List<Object?> get props => [];
}

final class TrackingInitial extends TrackingState {}

final class TrackingInProgress extends TrackingState {
  const TrackingInProgress({
    required this.currentLocation,
    required this.sessionId,
  });

  final LocationEntity? currentLocation;
  final String sessionId;

  TrackingInProgress copyWith({
    LocationEntity? currentLocation,
    String? sessionId,
  }) => TrackingInProgress(
        currentLocation: currentLocation ?? this.currentLocation,
        sessionId: sessionId ?? this.sessionId,
      );

  @override
  List<Object?> get props => [currentLocation, sessionId];
}

final class TrackingStopped extends TrackingState {}

final class LocationsLoading extends TrackingState {}

final class LocationsLoaded extends TrackingState {
  const LocationsLoaded(this.locations);
  final List<LocationEntity> locations;

  @override
  List<Object?> get props => [locations];
}

final class TrackingError extends TrackingState {
  const TrackingError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
