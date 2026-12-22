import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/learning/domain/entities/learning_title_order.dart';

List<String> sortedBy(LearningTitleOrder order, List<String> titles) =>
    [...titles]..sort(order.compare);

void main() {
  group('script buckets', () {
    test('latinFirst puts Latin titles before Arabic ones', () {
      expect(sortedBy(LearningTitleOrder.latinFirst, ['تعلم', 'Dart']), [
        'Dart',
        'تعلم',
      ]);
    });

    test('arabicFirst puts Arabic titles before Latin ones', () {
      expect(sortedBy(LearningTitleOrder.arabicFirst, ['Dart', 'تعلم']), [
        'تعلم',
        'Dart',
      ]);
    });

    for (final order in LearningTitleOrder.values) {
      test('$order puts digits, punctuation, emoji and other scripts last', () {
        expect(
          sortedBy(order, ['3D', 'Art', '#ops', '😀 fun', 'Ωmega', 'تصميم']),
          [
            ...(order == LearningTitleOrder.latinFirst
                ? ['Art', 'تصميم']
                : ['تصميم', 'Art']),
            '#ops',
            '3D',
            'Ωmega',
            '😀 fun',
          ],
        );
      });
    }
  });

  group('inside a bucket', () {
    test('case is ignored', () {
      expect(LearningTitleOrder.latinFirst.compare('dart', 'DART'), 0);
      expect(sortedBy(LearningTitleOrder.latinFirst, ['beta', 'Alpha']), [
        'Alpha',
        'beta',
      ]);
    });

    test('hamza and madda alef forms sort as a plain alef', () {
      for (final variant in ['أ', 'إ', 'آ', 'ٱ']) {
        expect(LearningTitleOrder.arabicFirst.compare('$variantدب', 'ادب'), 0);
      }
      expect(sortedBy(LearningTitleOrder.arabicFirst, ['بحث', 'أدب']), [
        'أدب',
        'بحث',
      ]);
    });

    test('taa marbuta sorts as haa and alef maqsura as yaa', () {
      expect(LearningTitleOrder.arabicFirst.compare('برمجة', 'برمجه'), 0);
      expect(LearningTitleOrder.arabicFirst.compare('مستوى', 'مستوي'), 0);
    });

    test('equal keys compare as equal', () {
      expect(LearningTitleOrder.arabicFirst.compare(' Dart ', 'dart'), 0);
    });
  });

  group('the order is total and transitive', () {
    const sample = [
      'Zeta',
      'alpha',
      'Alpha',
      'برمجة',
      'أدب',
      'ادب',
      '42',
      '',
      '😀',
      'Ωmega',
      'émigré',
      'zeta ',
      'يوغا',
      '!',
    ];

    for (final order in LearningTitleOrder.values) {
      test('$order sorts the same way twice', () {
        final once = sortedBy(order, sample);
        final twice = sortedBy(order, once.reversed.toList());

        for (final (index, title) in once.indexed) {
          expect(order.compare(title, twice[index]), 0);
        }
      });

      test('$order is antisymmetric and transitive over the sample', () {
        for (final a in sample) {
          for (final b in sample) {
            expect(order.compare(a, b).sign, -order.compare(b, a).sign);
            for (final c in sample) {
              if (order.compare(a, b) <= 0 && order.compare(b, c) <= 0) {
                expect(order.compare(a, c), lessThanOrEqualTo(0));
              }
            }
          }
        }
      });
    }
  });
}
