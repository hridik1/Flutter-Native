import '../entities/location_info.dart';

abstract class LocationRepository {
  Future<bool> requestPermission();
  Future<LocationInfo> getCurrentLocation();
  Stream<LocationInfo> watchLocation();
}
