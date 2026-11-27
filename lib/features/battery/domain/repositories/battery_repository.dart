import '../entities/battery_info.dart';

abstract class BatteryRepository {
  Future<int> getBatteryLevel();
  Future<BatteryInfo> getBatteryInfo();
  Stream<BatteryInfo> watchBatteryInfo();
  Stream<double> watchDeviceTilt();
}
