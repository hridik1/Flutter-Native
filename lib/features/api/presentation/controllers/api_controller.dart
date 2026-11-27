import 'package:flutter/foundation.dart';
import '../../../../core/errors/native_exception.dart';
import '../../domain/entities/api_response.dart';
import '../../domain/usecases/execute_api_request_usecase.dart';

class ApiController extends ChangeNotifier {
  final ExecuteApiRequestUseCase _useCase;

  ApiController(this._useCase);

  ApiResponse? _response;
  bool _isLoading = false;
  String? _errorMessage;

  ApiResponse? get response => _response;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> runGet({required String url, String? authToken}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _response = await _useCase.get(url: url, authToken: authToken);
    } on NativePlatformException catch (e) {
      _errorMessage = '[${e.code}] ${e.message}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> runPost({
    required String url,
    required Map<String, dynamic> body,
    String? authToken,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _response = await _useCase.post(
        url: url,
        body: body,
        authToken: authToken,
      );
    } on NativePlatformException catch (e) {
      _errorMessage = '[${e.code}] ${e.message}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
