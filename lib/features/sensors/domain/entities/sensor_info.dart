class SensorInfo {
  final double x;
  final double y;
  final double z;
  final int timestamp;

  const SensorInfo({
    required this.x,
    required this.y,
    required this.z,
    required this.timestamp,
  });

  const SensorInfo.zero() : x = 0.0, y = 0.0, z = 0.0, timestamp = 0;
}
