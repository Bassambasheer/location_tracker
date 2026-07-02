import 'dart:async';

import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/location_entity.dart';
import '../models/location_model.dart';

class BackgroundLocationDataSource {
  final _controller = StreamController<LocationEntity>.broadcast();
  Timer? _timer;

  Stream<LocationEntity> get stream => _controller.stream;

  void startTracking(ServiceInstance service) {
    _timer?.cancel();

    service.on('setSessionId').listen((event) {
      if (event != null && event['sessionId'] != null) {
        setSessionId(event['sessionId'] as String);
      }
    });

    _timer = Timer.periodic(
      const Duration(seconds: AppConstants.trackingIntervalSeconds),
      (_) => _fetchAndSave(service),
    );

    service.on('stopService').listen((_) {
      _timer?.cancel();
      service.stopSelf();
    });
  }

  Future<void> _fetchAndSave(ServiceInstance service) async {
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
        sessionId: _currentSessionId ?? 'default',
      );

      final box = await Hive.openBox<LocationModel>(AppConstants.locationsBoxName);
      await box.add(LocationModel.fromEntity(entity));
      await box.close();

      service.invoke('locationUpdate', {
        'latitude': entity.latitude,
        'longitude': entity.longitude,
        'accuracy': entity.accuracy,
        'timestamp': entity.timestamp.toIso8601String(),
        'sessionId': entity.sessionId,
      });
    } catch (_) {}
  }

  String? _currentSessionId;

  void setSessionId(String sessionId) {
    _currentSessionId = sessionId;
  }

  void stopTracking() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    _timer?.cancel();
    _controller.close();
  }
}
