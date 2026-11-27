import '../../domain/repositories/flashlight_repository.dart';
import '../datasources/flashlight_platform_datasource.dart';

class FlashlightRepositoryImpl implements FlashlightRepository {
  final FlashlightPlatformDataSource _dataSource;

  const FlashlightRepositoryImpl(this._dataSource);

  @override
  Future<bool> isAvailable() => _dataSource.isAvailable();

  @override
  Future<bool> turnOn() => _dataSource.turnOn();

  @override
  Future<bool> turnOff() => _dataSource.turnOff();
}
