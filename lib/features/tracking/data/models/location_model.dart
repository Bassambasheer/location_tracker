import 'package:hive_flutter/hive_flutter.dart';

import '../../domain/entities/location_entity.dart';

part 'location_model.g.dart';

@HiveType(typeId: 0)
class LocationModel extends HiveObject {
  LocationModel({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.timestamp,
    required this.sessionId,
  });

  @HiveField(0)
  double latitude;

  @HiveField(1)
  double longitude;

  @HiveField(2)
  double accuracy;

  @HiveField(3)
  DateTime timestamp;

  @HiveField(4)
  String sessionId;

  LocationEntity toEntity() => LocationEntity(
        id: key as int?,
        latitude: latitude,
        longitude: longitude,
        accuracy: accuracy,
        timestamp: timestamp,
        sessionId: sessionId,
      );

  static LocationModel fromEntity(LocationEntity entity) => LocationModel(
        latitude: entity.latitude,
        longitude: entity.longitude,
        accuracy: entity.accuracy,
        timestamp: entity.timestamp,
        sessionId: entity.sessionId,
      );
}
