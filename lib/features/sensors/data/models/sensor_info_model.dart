import '../../domain/entities/sensor_info.dart';

class SensorInfoModel extends SensorInfo {
  const SensorInfoModel({
    required super.x,
    required super.y,
    required super.z,
    required super.timestamp,
  });

  factory SensorInfoModel.fromMap(Map<dynamic, dynamic> map) {
    return SensorInfoModel(
      x: (map['x'] as num?)?.toDouble() ?? 0.0,
      y: (map['y'] as num?)?.toDouble() ?? 0.0,
      z: (map['z'] as num?)?.toDouble() ?? 0.0,
      timestamp: (map['timestamp'] as num?)?.toInt() ?? 0,
    );
  }
}
