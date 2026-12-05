import 'package:flutter/services.dart';

/// A file kept by the native side in a place that backups skip.
class DeviceMarkerHandler {
  const DeviceMarkerHandler();

  static const channel = MethodChannel('com.helbawy.my_hub/device');

  Future<bool> hasInstallMarker() async =>
      (await channel.invokeMethod<bool>('hasInstallMarker'))!;

  Future<void> createInstallMarker() =>
      channel.invokeMethod<void>('createInstallMarker');
}
