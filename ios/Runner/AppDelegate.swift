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
    registerDeviceChannel(engineBridge.applicationRegistrar.messenger())
  }

  private func registerDeviceChannel(_ messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "com.helbawy.my_hub/device", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        do {
          switch call.method {
          case "hasInstallMarker":
            result(FileManager.default.fileExists(atPath: try InstallMarker.url().path))
          case "createInstallMarker":
            try InstallMarker.create()
            result(nil)
          default:
            result(FlutterMethodNotImplemented)
          }
        } catch {
          result(
            FlutterError(code: "install_marker", message: error.localizedDescription, details: nil))
        }
      }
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

/// A file that backups never carry, so it proves the data was not restored.
private enum InstallMarker {
  static func url() throws -> URL {
    try FileManager.default
      .url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
      .appendingPathComponent("install_marker")
  }

  static func create() throws {
    var marker = try url()
    if !FileManager.default.fileExists(atPath: marker.path) {
      try Data().write(to: marker)
    }
    var values = URLResourceValues()
    values.isExcludedFromBackup = true
    try marker.setResourceValues(values)
  }
}
