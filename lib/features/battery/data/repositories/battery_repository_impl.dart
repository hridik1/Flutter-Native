import '../../domain/entities/battery_info.dart';
import '../../domain/repositories/battery_repository.dart';
import '../datasources/battery_platform_datasource.dart';

class BatteryRepositoryImpl implements BatteryRepository {
  final BatteryPlatformDataSource _dataSource;

  const BatteryRepositoryImpl(this._dataSource);

  @override
  Future<int> getBatteryLevel() => _dataSource.getBatteryLevel();

  @override
  Future<BatteryInfo> getBatteryInfo() => _dataSource.getBatteryInfo();

  @override
  Stream<BatteryInfo> watchBatteryInfo() => _dataSource.watchBatteryInfo();

  @override
  Stream<double> watchDeviceTilt() => _dataSource.watchDeviceTilt();
}
