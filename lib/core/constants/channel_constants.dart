class ChannelConstants {
  ChannelConstants._();

  // Battery
  static const String batteryMethodChannel = 'com.example.app/battery';
  static const String batteryEventChannel = 'com.example.app/battery_stream';
  static const String methodGetBatteryLevel = 'getBatteryLevel';
  static const String methodGetBatteryInfo = 'getBatteryInfo';

  // Flashlight
  static const String flashlightMethodChannel = 'com.example.app/flashlight';
  static const String methodTurnOnFlashlight = 'turnOn';
  static const String methodTurnOffFlashlight = 'turnOff';
  static const String methodIsFlashlightAvailable = 'isAvailable';

  // Location
  static const String locationMethodChannel = 'com.example.app/location';
  static const String locationEventChannel = 'com.example.app/location_stream';
  static const String methodGetCurrentLocation = 'getCurrentLocation';
  static const String methodRequestLocationPermission = 'requestPermission';

  // Sensors
  static const String sensorEventChannel = 'com.example.app/sensor';
  static const String tiltEventChannel = 'com.example.app/tilt_stream';

  // Native API
  static const String apiMethodChannel = 'com.example.app/api';
  static const String methodApiGet = 'get';
  static const String methodApiPost = 'post';
}
