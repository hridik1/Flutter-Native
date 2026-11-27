import 'package:flutter/services.dart';
import '../errors/native_exception.dart';

class PlatformChannelClient {
  const PlatformChannelClient();

  Future<T?> invokeMethod<T>(
    String channelName,
    String method, [
    dynamic arguments,
  ]) async {
    final channel = MethodChannel(channelName);
    try {
      return await channel.invokeMethod<T>(method, arguments);
    } on PlatformException catch (e) {
      throw NativePlatformException(
        code: e.code,
        message: e.message ?? 'Platform error while calling $method',
        details: e.details,
      );
    } on MissingPluginException catch (e) {
      throw NativePlatformException(
        code: 'MISSING_PLUGIN',
        message: e.message ?? 'Channel $channelName is not available',
      );
    }
  }

  Stream<dynamic> receiveBroadcastStream(
    String channelName, [
    dynamic arguments,
  ]) {
    final channel = EventChannel(channelName);
    return channel.receiveBroadcastStream(arguments).handleError((Object err) {
      if (err is PlatformException) {
        throw NativePlatformException(
          code: err.code,
          message: err.message ?? 'Stream error on $channelName',
          details: err.details,
        );
      }
      if (err is MissingPluginException) {
        throw NativePlatformException(
          code: 'MISSING_PLUGIN',
          message: err.message ?? 'Stream $channelName is not available',
        );
      }
      throw NativePlatformException(
        code: 'STREAM_ERROR',
        message: err.toString(),
      );
    });
  }
}
