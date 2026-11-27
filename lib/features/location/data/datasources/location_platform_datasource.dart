import '../../../../core/constants/channel_constants.dart';
import '../../../../core/errors/native_exception.dart';
import '../../../../core/platform_channels/platform_channel_client.dart';
import '../models/location_info_model.dart';

class LocationPlatformDataSource {
  final PlatformChannelClient _client;

  const LocationPlatformDataSource({
    PlatformChannelClient client = const PlatformChannelClient(),
  }) : _client = client;

  Future<bool> requestPermission() async {
    final granted = await _client.invokeMethod<bool>(
      ChannelConstants.locationMethodChannel,
      ChannelConstants.methodRequestLocationPermission,
    );
    return granted ?? false;
  }

  Future<LocationInfoModel> getCurrentLocation() async {
    final result = await _client.invokeMethod<dynamic>(
      ChannelConstants.locationMethodChannel,
      ChannelConstants.methodGetCurrentLocation,
    );
    if (result is Map) {
      return LocationInfoModel.fromMap(result);
    }
    throw const NativePlatformException(
      code: 'INVALID_RESPONSE',
      message: 'Unexpected location payload from native layer.',
    );
  }

  Stream<LocationInfoModel> watchLocation() {
    return _client
        .receiveBroadcastStream(ChannelConstants.locationEventChannel)
        .where((event) => event is Map)
        .map((event) => LocationInfoModel.fromMap(event as Map));
  }
}
