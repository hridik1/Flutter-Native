import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/errors/native_exception.dart';
import '../../domain/entities/sensor_info.dart';
import '../../domain/usecases/watch_accelerometer_usecase.dart';

class SensorController extends ChangeNotifier {
  final WatchAccelerometerUseCase _useCase;

  SensorController(this._useCase);

  SensorInfo _sensorInfo = const SensorInfo.zero();
  bool _isListening = false;
  String? _errorMessage;
  StreamSubscription<SensorInfo>? _subscription;

  SensorInfo get sensorInfo => _sensorInfo;
  bool get isListening => _isListening;
  String? get errorMessage => _errorMessage;

  void start() {
    if (_isListening) return;
    _isListening = true;
    _errorMessage = null;
    notifyListeners();

    _subscription = _useCase().listen(
      (info) {
        _sensorInfo = info;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (Object error) {
        _errorMessage = error is NativePlatformException
            ? error.message
            : error.toString();
        _isListening = false;
        notifyListeners();
      },
    );
  }

  void stop() {
    _subscription?.cancel();
    _subscription = null;
    _isListening = false;
    notifyListeners();
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
