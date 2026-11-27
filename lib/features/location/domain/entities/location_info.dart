class LocationInfo {
  final double latitude;
  final double longitude;
  final double altitude;
  final double accuracy;
  final double speed;
  final String provider;
  final int timestamp;

  const LocationInfo({
    required this.latitude,
    required this.longitude,
    required this.altitude,
    required this.accuracy,
    required this.speed,
    required this.provider,
    required this.timestamp,
  });
}
