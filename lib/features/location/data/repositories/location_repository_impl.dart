import '../../domain/entities/location_info.dart';
import '../../domain/repositories/location_repository.dart';
import '../datasources/location_platform_datasource.dart';

class LocationRepositoryImpl implements LocationRepository {
  final LocationPlatformDataSource _dataSource;

  const LocationRepositoryImpl(this._dataSource);

  @override
  Future<bool> requestPermission() => _dataSource.requestPermission();

  @override
  Future<LocationInfo> getCurrentLocation() => _dataSource.getCurrentLocation();

  @override
  Stream<LocationInfo> watchLocation() => _dataSource.watchLocation();
}
