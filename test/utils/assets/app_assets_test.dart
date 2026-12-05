import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/utils/assets/app_assets_icons.dart';
import 'package:my_hub/utils/assets/app_assets_images.dart';

void main() {
  test('registers exactly the icon files that exist', () {
    final files = Directory('assets/icons')
        .listSync()
        .map((file) => file.path)
        .where((path) => path.endsWith('.svg'));

    expect(AppAssetsIcons.all, unorderedEquals(files));
  });

  test('mirrors only registered icons', () {
    expect(AppAssetsIcons.all, containsAll(AppAssetsIcons.mirroredInRtl));
  });

  test('points at existing images', () {
    expect(File(AppAssetsImages.logoMark).existsSync(), isTrue);
  });
}
