import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/skills/domain/entities/name_order.dart';

List<String> sortedBy(NameOrder order, List<String> names) =>
    [...names]..sort(order.compare);

void main() {
  group('script buckets', () {
    test('latinFirst puts Latin names before Arabic ones', () {
      expect(sortedBy(NameOrder.latinFirst, ['برمجة', 'Design']), [
        'Design',
        'برمجة',
      ]);
    });

    test('arabicFirst puts Arabic names before Latin ones', () {
      expect(sortedBy(NameOrder.arabicFirst, ['Design', 'برمجة']), [
        'برمجة',
        'Design',
      ]);
    });

    for (final order in NameOrder.values) {
      test('$order puts digits, punctuation, emoji and other scripts last', () {
        expect(
          sortedBy(order, ['3D', 'Art', '#ops', '😀 fun', 'Ωmega', 'تصميم']),
          [
            ...(order == NameOrder.latinFirst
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
      expect(NameOrder.latinFirst.compare('dart', 'DART'), 0);
      expect(sortedBy(NameOrder.latinFirst, ['beta', 'Alpha']), [
        'Alpha',
        'beta',
      ]);
    });

    test('hamza and madda alef forms sort as a plain alef', () {
      for (final variant in ['أ', 'إ', 'آ', 'ٱ']) {
        expect(NameOrder.arabicFirst.compare('$variantدب', 'ادب'), 0);
      }
      expect(sortedBy(NameOrder.arabicFirst, ['بحث', 'أدب']), ['أدب', 'بحث']);
    });

    test('taa marbuta sorts as haa and alef maqsura as yaa', () {
      expect(NameOrder.arabicFirst.compare('برمجة', 'برمجه'), 0);
      expect(NameOrder.arabicFirst.compare('مستوى', 'مستوي'), 0);
    });

    test('equal keys compare as equal', () {
      expect(NameOrder.arabicFirst.compare(' Dart ', 'dart'), 0);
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

    for (final order in NameOrder.values) {
      test('$order sorts the same way twice', () {
        final once = sortedBy(order, sample);
        final twice = sortedBy(order, once.reversed.toList());

        for (final (index, name) in once.indexed) {
          expect(order.compare(name, twice[index]), 0);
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
