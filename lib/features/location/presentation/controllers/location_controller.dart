import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/errors/native_exception.dart';
import '../../domain/entities/location_info.dart';
import '../../domain/usecases/get_location_usecase.dart';

class LocationController extends ChangeNotifier {
  final GetLocationUseCase _useCase;

  LocationController(this._useCase);

  LocationInfo? _location;
  bool _isLoading = false;
  bool _isTracking = false;
  String? _errorMessage;
  StreamSubscription<LocationInfo>? _subscription;

  LocationInfo? get location => _location;
  bool get isLoading => _isLoading;
  bool get isTracking => _isTracking;
  String? get errorMessage => _errorMessage;

  Future<void> fetchCurrentLocation() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _location = await _useCase();
    } on NativePlatformException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleTracking() async {
    if (_isTracking) {
      stopTracking();
      return;
    }

    _errorMessage = null;
    notifyListeners();

    try {
      final granted = await _useCase.requestPermission();
      if (!granted) {
        _errorMessage = 'Location permission denied.';
        notifyListeners();
        return;
      }

      _isTracking = true;
      notifyListeners();

      _subscription = _useCase.watch().listen(
        (info) {
          _location = info;
          _errorMessage = null;
          notifyListeners();
        },
        onError: (Object error) {
          _errorMessage = error is NativePlatformException
              ? error.message
              : error.toString();
          _isTracking = false;
          notifyListeners();
        },
      );
    } on NativePlatformException catch (e) {
      _errorMessage = e.message;
      _isTracking = false;
      notifyListeners();
    }
  }

  void stopTracking() {
    _subscription?.cancel();
    _subscription = null;
    _isTracking = false;
    notifyListeners();
  }

  @override
  void dispose() {
    stopTracking();
    super.dispose();
  }
}
