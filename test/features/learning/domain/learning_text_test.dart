import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/learning/domain/entities/learning_text.dart';

void main() {
  group('keyOf', () {
    test('trims outer spaces', () {
      expect(keyOf('  Dart \n'), 'dart');
    });

    test('lower-cases Latin letters', () {
      expect(keyOf('FLUTTER'), 'flutter');
    });

    test('leaves Arabic letters as they are', () {
      expect(keyOf(' تعلم '), 'تعلم');
    });

    test('tags that differ only in case and outer spaces share a key', () {
      expect(keyOf('Dart '), keyOf(' dart'));
    });
  });
}
