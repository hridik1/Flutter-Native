class BatteryInfo {
  final int level;
  final String status;
  final String chargingType;
  final String health;
  final String temperature;
  final String voltage;
  final String batteryCapacity;
  final String realCapacity;
  final String cycles;
  final String timeLabel;
  final String timeEstimate;

  const BatteryInfo({
    required this.level,
    required this.status,
    required this.chargingType,
    required this.health,
    required this.temperature,
    required this.voltage,
    required this.batteryCapacity,
    required this.realCapacity,
    required this.cycles,
    required this.timeLabel,
    required this.timeEstimate,
  });

  const BatteryInfo.initial()
    : level = 0,
      status = '--',
      chargingType = '--',
      health = '--',
      temperature = '--',
      voltage = '--',
      batteryCapacity = '--',
      realCapacity = '--',
      cycles = '--',
      timeLabel = 'Time to empty',
      timeEstimate = '--';

  bool get isCharging => status == 'Charging';
}
