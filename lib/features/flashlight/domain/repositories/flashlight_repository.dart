abstract class FlashlightRepository {
  Future<bool> isAvailable();
  Future<bool> turnOn();
  Future<bool> turnOff();
}
