import '../entities/location_entity.dart';
import '../repositories/tracking_repository.dart';

class StartTrackingUseCase {
  const StartTrackingUseCase(this._repository);
  final TrackingRepository _repository;

  Future<void> call(String sessionId) => _repository.startTracking(sessionId);
}

class StopTrackingUseCase {
  const StopTrackingUseCase(this._repository);
  final TrackingRepository _repository;

  Future<void> call() => _repository.stopTracking();
}

class GetLocationsUseCase {
  const GetLocationsUseCase(this._repository);
  final TrackingRepository _repository;

  Future<List<LocationEntity>> call() => _repository.getLocations();
}

class WatchLocationStreamUseCase {
  const WatchLocationStreamUseCase(this._repository);
  final TrackingRepository _repository;

  Stream<LocationEntity> call() => _repository.locationStream;
}

class SaveLocationUseCase {
  const SaveLocationUseCase(this._repository);
  final TrackingRepository _repository;

  Future<void> call(LocationEntity location) => _repository.saveLocation(location);
}
