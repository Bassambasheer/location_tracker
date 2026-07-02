import 'package:equatable/equatable.dart';

class LocationEntity extends Equatable {
  const LocationEntity({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.timestamp,
    required this.sessionId,
  });

  final int? id;
  final double latitude;
  final double longitude;
  final double accuracy;
  final DateTime timestamp;
  final String sessionId;

  @override
  List<Object?> get props => [id, latitude, longitude, accuracy, timestamp, sessionId];
}
