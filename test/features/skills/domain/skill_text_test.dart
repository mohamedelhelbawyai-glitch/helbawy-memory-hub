import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/skills/domain/entities/skill_text.dart';

void main() {
  group('keyOf', () {
    test('trims outer spaces', () {
      expect(keyOf('  Dart \n'), 'dart');
    });

    test('lower-cases Latin letters', () {
      expect(keyOf('FLUTTER'), 'flutter');
    });

    test('leaves Arabic letters as they are', () {
      expect(keyOf(' برمجة '), 'برمجة');
    });

    test('names that differ only in case and outer spaces share a key', () {
      expect(keyOf('Programming'), keyOf(' programming'));
    });
  });
}
