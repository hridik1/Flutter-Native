import '../../../../core/constants/channel_constants.dart';
import '../../../../core/errors/native_exception.dart';
import '../../../../core/platform_channels/platform_channel_client.dart';
import '../models/api_response_model.dart';

class ApiPlatformDataSource {
  final PlatformChannelClient _client;

  const ApiPlatformDataSource({
    PlatformChannelClient client = const PlatformChannelClient(),
  }) : _client = client;

  Future<ApiResponseModel> get({
    required String url,
    String? authToken,
    Map<String, String>? headers,
  }) async {
    final result = await _client.invokeMethod<dynamic>(
      ChannelConstants.apiMethodChannel,
      ChannelConstants.methodApiGet,
      {
        'url': url,
        if (authToken != null && authToken.isNotEmpty) 'authToken': authToken,
        if (headers != null && headers.isNotEmpty) 'headers': headers,
      },
    );
    if (result is Map) {
      return ApiResponseModel.fromMap(result);
    }
    throw const NativePlatformException(
      code: 'INVALID_RESPONSE',
      message: 'Unexpected API payload from native layer.',
    );
  }

  Future<ApiResponseModel> post({
    required String url,
    required Map<String, dynamic> body,
    String? authToken,
    Map<String, String>? headers,
  }) async {
    final result = await _client.invokeMethod<dynamic>(
      ChannelConstants.apiMethodChannel,
      ChannelConstants.methodApiPost,
      {
        'url': url,
        'body': body,
        if (authToken != null && authToken.isNotEmpty) 'authToken': authToken,
        if (headers != null && headers.isNotEmpty) 'headers': headers,
      },
    );
    if (result is Map) {
      return ApiResponseModel.fromMap(result);
    }
    throw const NativePlatformException(
      code: 'INVALID_RESPONSE',
      message: 'Unexpected API payload from native layer.',
    );
  }
}
