import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/errors/native_exception.dart';
import '../../domain/entities/battery_info.dart';
import '../../domain/usecases/get_battery_info_usecase.dart';

class BatteryController extends ChangeNotifier {
  final GetBatteryInfoUseCase _getBatteryInfoUseCase;

  BatteryController(this._getBatteryInfoUseCase);

  BatteryInfo _batteryInfo = const BatteryInfo.initial();
  String? _errorMessage;
  double _targetTilt = 0.0;

  StreamSubscription<BatteryInfo>? _batterySub;
  StreamSubscription<double>? _tiltSub;

  BatteryInfo get batteryInfo => _batteryInfo;
  String? get errorMessage => _errorMessage;
  double get targetTilt => _targetTilt;

  void start() {
    _batterySub?.cancel();
    _batterySub = _getBatteryInfoUseCase.watch().listen(
      (info) {
        _batteryInfo = info;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (Object error) {
        _errorMessage = error is NativePlatformException
            ? error.message
            : error.toString();
        notifyListeners();
      },
    );

    _tiltSub?.cancel();
    _tiltSub = _getBatteryInfoUseCase.watchTilt().listen(
      (tilt) {
        _targetTilt = tilt;
      },
      onError: (_) {
        // Ignore on devices/platforms without gravity/accelerometer sensors.
      },
    );

    refresh();
  }

  Future<void> refresh() async {
    try {
      _batteryInfo = await _getBatteryInfoUseCase();
      _errorMessage = null;
      notifyListeners();
    } on NativePlatformException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _batterySub?.cancel();
    _tiltSub?.cancel();
    super.dispose();
  }
}
