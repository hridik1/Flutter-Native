import '../../domain/entities/sensor_info.dart';
import '../../domain/repositories/sensor_repository.dart';
import '../datasources/sensor_platform_datasource.dart';

class SensorRepositoryImpl implements SensorRepository {
  final SensorPlatformDataSource _dataSource;

  const SensorRepositoryImpl(this._dataSource);

  @override
  Stream<SensorInfo> watchAccelerometer() => _dataSource.watchAccelerometer();
}
