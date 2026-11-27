import '../entities/api_response.dart';

abstract class ApiRepository {
  Future<ApiResponse> get({
    required String url,
    String? authToken,
    Map<String, String>? headers,
  });

  Future<ApiResponse> post({
    required String url,
    required Map<String, dynamic> body,
    String? authToken,
    Map<String, String>? headers,
  });
}
