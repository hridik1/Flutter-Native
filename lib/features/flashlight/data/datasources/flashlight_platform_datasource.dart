import '../../../../core/constants/channel_constants.dart';
import '../../../../core/platform_channels/platform_channel_client.dart';

class FlashlightPlatformDataSource {
  final PlatformChannelClient _client;

  const FlashlightPlatformDataSource({
    PlatformChannelClient client = const PlatformChannelClient(),
  }) : _client = client;

  Future<bool> isAvailable() async {
    final result = await _client.invokeMethod<bool>(
      ChannelConstants.flashlightMethodChannel,
      ChannelConstants.methodIsFlashlightAvailable,
    );
    return result ?? false;
  }

  Future<bool> turnOn() async {
    final result = await _client.invokeMethod<bool>(
      ChannelConstants.flashlightMethodChannel,
      ChannelConstants.methodTurnOnFlashlight,
    );
    return result ?? true;
  }

  Future<bool> turnOff() async {
    final result = await _client.invokeMethod<bool>(
      ChannelConstants.flashlightMethodChannel,
      ChannelConstants.methodTurnOffFlashlight,
    );
    return result ?? false;
  }
}
