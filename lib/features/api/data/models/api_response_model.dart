import '../../domain/entities/api_response.dart';

class ApiResponseModel extends ApiResponse {
  const ApiResponseModel({
    required super.statusCode,
    required super.body,
  });

  factory ApiResponseModel.fromMap(Map<dynamic, dynamic> map) {
    return ApiResponseModel(
      statusCode: (map['statusCode'] as num?)?.toInt() ?? 0,
      body: (map['body'] as String?) ?? '',
    );
  }
}
