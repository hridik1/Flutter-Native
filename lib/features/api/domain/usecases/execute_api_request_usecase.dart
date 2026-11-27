import '../entities/api_response.dart';
import '../repositories/api_repository.dart';

class ExecuteApiRequestUseCase {
  final ApiRepository _repository;

  const ExecuteApiRequestUseCase(this._repository);

  Future<ApiResponse> get({
    required String url,
    String? authToken,
    Map<String, String>? headers,
  }) {
    return _repository.get(url: url, authToken: authToken, headers: headers);
  }

  Future<ApiResponse> post({
    required String url,
    required Map<String, dynamic> body,
    String? authToken,
    Map<String, String>? headers,
  }) {
    return _repository.post(
      url: url,
      body: body,
      authToken: authToken,
      headers: headers,
    );
  }
}
