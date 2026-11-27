import '../../domain/entities/api_response.dart';
import '../../domain/repositories/api_repository.dart';
import '../datasources/api_platform_datasource.dart';

class ApiRepositoryImpl implements ApiRepository {
  final ApiPlatformDataSource _dataSource;

  const ApiRepositoryImpl(this._dataSource);

  @override
  Future<ApiResponse> get({
    required String url,
    String? authToken,
    Map<String, String>? headers,
  }) {
    return _dataSource.get(url: url, authToken: authToken, headers: headers);
  }

  @override
  Future<ApiResponse> post({
    required String url,
    required Map<String, dynamic> body,
    String? authToken,
    Map<String, String>? headers,
  }) {
    return _dataSource.post(
      url: url,
      body: body,
      authToken: authToken,
      headers: headers,
    );
  }
}
