import 'dart:async';

import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/repositories/tracking_repository.dart';
import '../datasources/location_local_datasource.dart';

class TrackingRepositoryImpl implements TrackingRepository {
  TrackingRepositoryImpl({
    required LocationLocalDataSource localDataSource,
    required FlutterBackgroundService backgroundService,
  })  : _localDataSource = localDataSource,
        _backgroundService = backgroundService;

  final LocationLocalDataSource _localDataSource;
  final FlutterBackgroundService _backgroundService;
  final _locationController = StreamController<LocationEntity>.broadcast();
  StreamSubscription? _serviceSubscription;
  bool _isTracking = false;

  @override
  bool get isTracking => _isTracking;

  @override
  Stream<LocationEntity> get locationStream => _locationController.stream;

  @override
  Future<void> startTracking(String sessionId) async {
    final hasPermission = await _ensurePermissions();
    if (!hasPermission) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.trackingPrefsKey, true);
    await prefs.setString('current_session_id', sessionId);

    await _backgroundService.startService();
    _backgroundService.invoke('setSessionId', {'sessionId': sessionId});

    _serviceSubscription?.cancel();
    _serviceSubscription = _backgroundService.on('locationUpdate').listen((data) {
      if (data == null) return;
      final entity = LocationEntity(
        id: null,
        latitude: (data['latitude'] as num).toDouble(),
        longitude: (data['longitude'] as num).toDouble(),
        accuracy: (data['accuracy'] as num).toDouble(),
        timestamp: DateTime.parse(data['timestamp'] as String),
        sessionId: data['sessionId'] as String,
      );
      _locationController.add(entity);
    });

    _isTracking = true;

    // Fetch and save the first location immediately without blocking the UI flow
    _fetchAndSaveInitial(sessionId);
  }

  Future<void> _fetchAndSaveInitial(String sessionId) async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final entity = LocationEntity(
        id: null,
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
        timestamp: DateTime.now(),
        sessionId: sessionId,
      );

      await saveLocation(entity);
      _locationController.add(entity);
    } catch (_) {}
  }

  @override
  Future<void> stopTracking() async {
    _backgroundService.invoke('stopService', null);
    _serviceSubscription?.cancel();
    _serviceSubscription = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.trackingPrefsKey, false);

    _isTracking = false;
  }

  @override
  Future<List<LocationEntity>> getLocations() => _localDataSource.getAllLocations();

  @override
  Future<void> saveLocation(LocationEntity location) =>
      _localDataSource.insertLocation(location);

  @override
  Future<void> clearAll() => _localDataSource.clearAll();

  Future<bool> _ensurePermissions() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }
}
