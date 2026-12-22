import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/handlers/preferences_handler.dart';
import 'package:my_hub/shared/list_query/data/repositories/list_sort_repository_impl.dart';
import 'package:my_hub/shared/list_query/domain/entities/list_sort.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ListSortRepositoryImpl repository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repository = const ListSortRepositoryImpl(PreferencesHandler());
  });

  const title = ListSort(SortField.title, SortDirection.ascending);

  test('nothing saved is no sort', () async {
    expect(await repository.load(ListId.goals), isNull);
  });

  test('a saved sort is read back', () async {
    final result = await repository.save(ListId.notes, title);

    expect(result, isA<Success<void>>());
    expect(await repository.load(ListId.notes), title);
  });

  test('each list keeps its own sort', () async {
    await repository.save(ListId.notes, title);
    await repository.save(
      ListId.goals,
      const ListSort(SortField.date, SortDirection.descending),
    );

    expect(await repository.load(ListId.notes), title);
    expect(await repository.load(ListId.certificates), isNull);
    expect((await repository.load(ListId.goals))!.field, SortField.date);
  });

  test('saving null forgets the sort', () async {
    await repository.save(ListId.goals, title);

    await repository.save(ListId.goals, null);

    expect(await repository.load(ListId.goals), isNull);
  });

  test('an unreadable stored value is the default order', () async {
    SharedPreferences.setMockInitialValues({'list_sort.goals': 'garbage'});

    expect(await repository.load(ListId.goals), isNull);
  });

  test('the value is stored under list_sort.<list>', () async {
    await repository.save(ListId.certificates, title);

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('list_sort.certificates'), 'title:ascending');
  });
}
