import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    registerPrivacyChannel(engineBridge.applicationRegistrar.messenger())
  }

  private func registerPrivacyChannel(_ messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "com.helbawy.my_hub/privacy", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        guard call.method == "setPreviewHidden", let isHidden = call.arguments as? Bool else {
          result(FlutterMethodNotImplemented)
          return
        }
        PreviewPrivacy.isHidden = isHidden
        result(nil)
      }
  }
}
