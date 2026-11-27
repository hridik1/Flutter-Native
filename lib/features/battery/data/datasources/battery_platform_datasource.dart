import '../../../../core/constants/channel_constants.dart';
import '../../../../core/platform_channels/platform_channel_client.dart';
import '../models/battery_info_model.dart';

class BatteryPlatformDataSource {
  final PlatformChannelClient _client;

  const BatteryPlatformDataSource({
    PlatformChannelClient client = const PlatformChannelClient(),
  }) : _client = client;

  Future<int> getBatteryLevel() async {
    final result = await _client.invokeMethod<int>(
      ChannelConstants.batteryMethodChannel,
      ChannelConstants.methodGetBatteryLevel,
    );
    return (result ?? 0).clamp(0, 100);
  }

  Future<BatteryInfoModel> getBatteryInfo() async {
    final result = await _client.invokeMethod<dynamic>(
      ChannelConstants.batteryMethodChannel,
      ChannelConstants.methodGetBatteryInfo,
    );
    if (result is Map) {
      return BatteryInfoModel.fromMap(result);
    }
    return const BatteryInfoModel(
      level: 0,
      status: '--',
      chargingType: '--',
      health: '--',
      temperature: '--',
      voltage: '--',
      batteryCapacity: '--',
      realCapacity: '--',
      cycles: '--',
      timeLabel: 'Time to empty',
      timeEstimate: '--',
    );
  }

  Stream<BatteryInfoModel> watchBatteryInfo() {
    return _client
        .receiveBroadcastStream(ChannelConstants.batteryEventChannel)
        .where((event) => event is Map)
        .map((event) => BatteryInfoModel.fromMap(event as Map));
  }

  Stream<double> watchDeviceTilt() {
    return _client
        .receiveBroadcastStream(ChannelConstants.tiltEventChannel)
        .where((event) => event is num)
        .map((event) => (event as num).toDouble().clamp(-1.0, 1.0));
  }
}
