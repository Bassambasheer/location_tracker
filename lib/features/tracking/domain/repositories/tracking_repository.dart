import '../entities/location_entity.dart';

abstract class TrackingRepository {
  Future<void> startTracking(String sessionId);
  Future<void> stopTracking();
  Stream<LocationEntity> get locationStream;
  Future<List<LocationEntity>> getLocations();
  Future<void> saveLocation(LocationEntity location);
  Future<void> clearAll();
  bool get isTracking;
}
