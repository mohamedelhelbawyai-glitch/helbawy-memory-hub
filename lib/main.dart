import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import 'app/app.dart';
import 'app/di/service_locator.dart';
import 'configurations/asset_licenses.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  registerAssetLicenses();
  registerDependencies(GetIt.instance);
  runApp(MyHubApp(locator: GetIt.instance));
}
