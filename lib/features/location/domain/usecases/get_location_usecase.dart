import '../entities/location_info.dart';
import '../repositories/location_repository.dart';

class GetLocationUseCase {
  final LocationRepository _repository;

  const GetLocationUseCase(this._repository);

  Future<bool> requestPermission() => _repository.requestPermission();

  Future<LocationInfo> call() => _repository.getCurrentLocation();

  Stream<LocationInfo> watch() => _repository.watchLocation();
}
