import '../entities/battery_info.dart';
import '../repositories/battery_repository.dart';

class GetBatteryInfoUseCase {
  final BatteryRepository _repository;

  const GetBatteryInfoUseCase(this._repository);

  Future<BatteryInfo> call() => _repository.getBatteryInfo();

  Stream<BatteryInfo> watch() => _repository.watchBatteryInfo();

  Stream<double> watchTilt() => _repository.watchDeviceTilt();
}
