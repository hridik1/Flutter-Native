import '../repositories/flashlight_repository.dart';

class ToggleFlashlightUseCase {
  final FlashlightRepository _repository;

  const ToggleFlashlightUseCase(this._repository);

  Future<bool> checkAvailability() => _repository.isAvailable();

  Future<bool> call(bool enable) {
    return enable ? _repository.turnOn() : _repository.turnOff();
  }
}
