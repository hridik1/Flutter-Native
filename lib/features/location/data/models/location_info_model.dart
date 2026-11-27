import '../../domain/entities/location_info.dart';

class LocationInfoModel extends LocationInfo {
  const LocationInfoModel({
    required super.latitude,
    required super.longitude,
    required super.altitude,
    required super.accuracy,
    required super.speed,
    required super.provider,
    required super.timestamp,
  });

  factory LocationInfoModel.fromMap(Map<dynamic, dynamic> map) {
    return LocationInfoModel(
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      altitude: (map['altitude'] as num?)?.toDouble() ?? 0.0,
      accuracy: (map['accuracy'] as num?)?.toDouble() ?? 0.0,
      speed: (map['speed'] as num?)?.toDouble() ?? 0.0,
      provider: (map['provider'] as String?) ?? 'unknown',
      timestamp: (map['timestamp'] as num?)?.toInt() ?? 0,
    );
  }
}
