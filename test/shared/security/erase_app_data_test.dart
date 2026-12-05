import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/shared/local_data/domain/repositories/local_data.dart';
import 'package:my_hub/shared/preferences/domain/repositories/preferences_repository.dart';
import 'package:my_hub/shared/security/domain/repositories/lock_repository.dart';
import 'package:my_hub/shared/security/domain/usecases/erase_app_data.dart';

final _steps = <String>[];

Future<Result<void>> _step(String name, {bool fails = false}) async {
  _steps.add(name);
  return fails
      ? const Failed(Failure(FailureKind.resetFailed))
      : const Success(null);
}

class _Data implements LocalData {
  bool fails = false;

  @override
  Future<Result<void>> eraseAll() => _step('data', fails: fails);
}

class _Lock implements LockRepository {
  @override
  Future<Result<void>> eraseAll() => _step('lock');

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Preferences implements PreferencesRepository {
  @override
  Future<Result<void>> clear() => _step('preferences');

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final data = _Data();
  final erase = EraseAppData(data, _Lock(), _Preferences());

  setUp(() {
    _steps.clear();
    data.fails = false;
  });

  test('erases the records first, then the lock, then preferences', () async {
    expect(await erase(), isA<Success<void>>());

    expect(_steps, ['data', 'lock', 'preferences']);
  });

  test('records that cannot be erased keep the lock', () async {
    data.fails = true;

    expect(await erase(), isA<Failed<void>>());
    expect(_steps, ['data']);

    data.fails = false;
    expect(await erase(), isA<Success<void>>());
    expect(_steps, ['data', 'data', 'lock', 'preferences']);
  });
}
