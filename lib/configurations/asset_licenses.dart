import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const Map<String, String> _licenseFiles = {
  'Geist': 'assets/licenses/OFL-Geist.txt',
  'IBM Plex Sans Arabic': 'assets/licenses/OFL-IBMPlexSansArabic.txt',
  'Lucide': 'assets/licenses/LICENSE-lucide.txt',
};

/// Lists the bundled fonts and icons on Flutter's license page.
void registerAssetLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(key: name, value: path) in _licenseFiles.entries) {
      yield LicenseEntryWithLineBreaks([
        name,
      ], await rootBundle.loadString(path));
    }
  });
}
