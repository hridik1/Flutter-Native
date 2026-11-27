import '../../../../core/constants/channel_constants.dart';
import '../../../../core/platform_channels/platform_channel_client.dart';
import '../models/sensor_info_model.dart';

class SensorPlatformDataSource {
  final PlatformChannelClient _client;

  const SensorPlatformDataSource({
    PlatformChannelClient client = const PlatformChannelClient(),
  }) : _client = client;

  Stream<SensorInfoModel> watchAccelerometer() {
    return _client
        .receiveBroadcastStream(ChannelConstants.sensorEventChannel)
        .where((event) => event is Map)
        .map((event) => SensorInfoModel.fromMap(event as Map));
  }
}
