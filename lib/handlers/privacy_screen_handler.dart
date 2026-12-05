import 'package:flutter/services.dart';

/// Hides the app preview in the operating system's app switcher.
class PrivacyScreenHandler {
  const PrivacyScreenHandler();

  static const channel = MethodChannel('com.helbawy.my_hub/privacy');

  Future<void> setPreviewHidden(bool isHidden) async {
    try {
      await channel.invokeMethod<void>('setPreviewHidden', isHidden);
    } on MissingPluginException {
      // Only Android and iOS implement the channel.
    }
  }
}
