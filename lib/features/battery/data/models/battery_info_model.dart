import '../../domain/entities/battery_info.dart';

class BatteryInfoModel extends BatteryInfo {
  const BatteryInfoModel({
    required super.level,
    required super.status,
    required super.chargingType,
    required super.health,
    required super.temperature,
    required super.voltage,
    required super.batteryCapacity,
    required super.realCapacity,
    required super.cycles,
    required super.timeLabel,
    required super.timeEstimate,
  });

  factory BatteryInfoModel.fromMap(Map<dynamic, dynamic> map) {
    final rawLevel = map['level'];
    return BatteryInfoModel(
      level: rawLevel is int ? rawLevel.clamp(0, 100) : 0,
      status: _readString(map['status'], '--'),
      chargingType: _readString(map['chargingType'], '--'),
      health: _readString(map['health'], '--'),
      temperature: _readString(map['temperature'], '--'),
      voltage: _readString(map['voltage'], '--'),
      batteryCapacity: _readString(map['batteryCapacity'], '--'),
      realCapacity: _readString(map['realCapacity'], '--'),
      cycles: _readString(map['cycles'], '--'),
      timeLabel: _readString(map['timeLabel'], 'Time to empty'),
      timeEstimate: _readString(map['timeEstimate'], '--'),
    );
  }

  static String _readString(dynamic value, String fallback) {
    if (value is String && value.isNotEmpty) return value;
    return fallback;
  }
}
