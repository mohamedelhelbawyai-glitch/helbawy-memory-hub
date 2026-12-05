import 'package:flutter/services.dart';

/// The settings that differ between the app flavors.
enum AppEnvironment {
  staging(apiBaseUrl: ''),
  production(apiBaseUrl: '');

  const AppEnvironment({required this.apiBaseUrl});

  final String apiBaseUrl;

  /// The environment of the flavor this app was built with.
  static AppEnvironment get current => fromFlavor(appFlavor);

  /// A build without a flavor uses staging, never production.
  static AppEnvironment fromFlavor(String? flavor) {
    return flavor == null ? staging : values.byName(flavor);
  }
}
