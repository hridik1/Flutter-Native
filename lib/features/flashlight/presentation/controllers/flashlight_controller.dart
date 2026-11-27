import 'package:flutter/foundation.dart';
import '../../../../core/errors/native_exception.dart';
import '../../domain/entities/flashlight_state.dart';
import '../../domain/usecases/toggle_flashlight_usecase.dart';

class FlashlightController extends ChangeNotifier {
  final ToggleFlashlightUseCase _toggleFlashlightUseCase;

  FlashlightController(this._toggleFlashlightUseCase);

  FlashlightState _state = const FlashlightState.initial();
  bool _isBusy = false;
  String? _errorMessage;

  FlashlightState get state => _state;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  Future<void> init() async {
    try {
      final available = await _toggleFlashlightUseCase.checkAvailability();
      _state = _state.copyWith(isAvailable: available);
      _errorMessage = null;
      notifyListeners();
    } on NativePlatformException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
    }
  }

  Future<void> toggle() async {
    if (_isBusy) return;
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newState = await _toggleFlashlightUseCase(!_state.isOn);
      _state = _state.copyWith(isOn: newState);
    } on NativePlatformException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }
}
