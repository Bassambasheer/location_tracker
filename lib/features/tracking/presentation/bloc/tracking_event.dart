part of 'tracking_bloc.dart';

sealed class TrackingEvent extends Equatable {
  const TrackingEvent();

  @override
  List<Object?> get props => [];
}

final class StartTracking extends TrackingEvent {}

final class StopTracking extends TrackingEvent {}

final class LocationReceived extends TrackingEvent {
  const LocationReceived(this.location);
  final LocationEntity location;

  @override
  List<Object?> get props => [location];
}

final class LoadLocations extends TrackingEvent {}
