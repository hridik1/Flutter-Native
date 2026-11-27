import '../entities/sensor_info.dart';
import '../repositories/sensor_repository.dart';

class WatchAccelerometerUseCase {
  final SensorRepository _repository;

  const WatchAccelerometerUseCase(this._repository);

  Stream<SensorInfo> call() => _repository.watchAccelerometer();
}
