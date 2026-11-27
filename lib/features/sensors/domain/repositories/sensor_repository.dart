import '../entities/sensor_info.dart';

abstract class SensorRepository {
  Stream<SensorInfo> watchAccelerometer();
}
