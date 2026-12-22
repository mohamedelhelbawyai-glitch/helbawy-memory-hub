import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/shared/local_data/domain/data_changes.dart';

void main() {
  test('notify reaches every listener', () async {
    final changes = DataChanges();
    var first = 0;
    var second = 0;
    final subscriptions = [
      changes.changes.listen((_) => first++),
      changes.changes.listen((_) => second++),
    ];

    changes.notify();
    await Future<void>.delayed(Duration.zero);

    expect((first, second), (1, 1));
    for (final subscription in subscriptions) {
      await subscription.cancel();
    }
  });

  test('a listener added later does not see earlier changes', () async {
    final changes = DataChanges()..notify();
    var seen = 0;
    final subscription = changes.changes.listen((_) => seen++);

    await Future<void>.delayed(Duration.zero);

    expect(seen, 0);
    await subscription.cancel();
  });

  test('notify after close does nothing', () {
    final changes = DataChanges();
    changes.close();

    expect(changes.notify, returnsNormally);
  });
}
