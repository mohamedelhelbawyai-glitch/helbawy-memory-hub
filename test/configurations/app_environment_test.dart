import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/configurations/app_environment.dart';

void main() {
  test('maps each flavor name to its environment', () {
    expect(AppEnvironment.fromFlavor('staging'), AppEnvironment.staging);
    expect(AppEnvironment.fromFlavor('production'), AppEnvironment.production);
  });

  test('falls back to staging without a flavor', () {
    expect(AppEnvironment.fromFlavor(null), AppEnvironment.staging);
  });

  test('rejects an unknown flavor', () {
    expect(() => AppEnvironment.fromFlavor('qa'), throwsArgumentError);
  });
}
