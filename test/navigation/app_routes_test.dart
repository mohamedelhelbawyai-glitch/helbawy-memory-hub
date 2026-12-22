import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/navigation/app_routes.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';

void main() {
  test('search has its own path', () {
    expect(AppRoutes.search, '/search');
  });

  test('entry points at the detail screen of its type', () {
    expect(AppRoutes.entry(EntryType.goal, 3), AppRoutes.goal(3));
    expect(AppRoutes.entry(EntryType.note, 4), AppRoutes.note(4));
    expect(AppRoutes.entry(EntryType.certificate, 5), AppRoutes.certificate(5));
  });

  test('tag encodes the label into the path', () {
    expect(AppRoutes.tag('work'), '/tags/work');
    expect(AppRoutes.tag('a b/c'), '/tags/a%20b%2Fc');
    expect(AppRoutes.tag('وسم'), '/tags/${Uri.encodeComponent('وسم')}');
  });
}
