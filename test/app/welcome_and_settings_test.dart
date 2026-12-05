import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

void main() {
  testWidgets('first launch: three steps, no account, then Home', (
    tester,
  ) async {
    emptyStorage();
    final app = AppHarness(tester);
    await app.launch();

    expect(find.text('Choose your language'), findsOneWidget);
    expect(find.text('Step 1 of 3'), findsOneWidget);
    await app.tapText('Next');
    expect(find.text('Choose your theme'), findsOneWidget);
    await app.tapText('Next');
    expect(
      find.text('No account. No sign-in. Everything stays on this device.'),
      findsOneWidget,
    );
    await app.tapText('Get started');
    expect(find.text('Nothing here yet'), findsOneWidget);
    expect(find.byTooltip('Lock now'), findsNothing);

    await app.launch();
    expect(find.text('Nothing here yet'), findsOneWidget);
    await app.close();
  });

  testWidgets('a lock can be set up during the welcome', (tester) async {
    emptyStorage();
    final app = AppHarness(tester);
    await app.launch();
    await app.tapText('Next');
    await app.tapText('Next');

    await app.tapText('App lock');
    await app.enterPin('1234');
    await app.enterPin('1234');
    expect(find.text('PIN is set'), findsOneWidget);
    expect(app.privacy.isHidden, isTrue);

    await app.tapText('Get started');
    expect(find.byTooltip('Lock now'), findsOneWidget);
    await app.close();
  });

  testWidgets('system back goes to the previous welcome step', (tester) async {
    emptyStorage();
    final app = AppHarness(tester);
    await app.launch();
    await app.tapText('Next');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Choose your language'), findsOneWidget);
    await app.close();
  });

  for (final (device, heading) in [
    ('ar', 'اختر لغتك'),
    ('en', 'Choose your language'),
    ('fr', 'Choose your language'),
  ]) {
    testWidgets('a "$device" phone starts the app accordingly', (tester) async {
      tester.platformDispatcher.localesTestValue = [Locale(device)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      emptyStorage();
      final app = AppHarness(tester);
      await app.launch();

      expect(find.text(heading), findsOneWidget);
      await app.close();
    });
  }

  testWidgets('the system theme follows the phone while running', (
    tester,
  ) async {
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    seedFinishedOwner();
    final app = AppHarness(tester);
    await app.launch();
    Brightness brightness() =>
        Theme.of(tester.element(find.text('Nothing here yet'))).brightness;

    expect(brightness(), Brightness.light);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.dark);
    await app.close();
  });

  testWidgets('theme and language switch in place and survive a restart', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    await app.launch();
    await app.tapText('Settings');

    await app.tapText('Dark');
    await app.tapText('العربية');

    final title = find.text('// المظهر');
    expect(find.text('// appearance'), findsNothing);
    final context = tester.element(find.text('اللغة'));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(title, findsWidgets);

    await app.launch();
    expect(find.text('لا شيء هنا بعد'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('لا شيء هنا بعد'))).brightness,
      Brightness.dark,
    );
    await app.close();
  });

  testWidgets('biometric unlock waits for a PIN', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    await app.launch();
    await app.tapText('Settings');

    expect(find.text('Turn on app lock first.'), findsOneWidget);
    expect(find.text('Change PIN'), findsNothing);
    await app.close();
  });

  testWidgets('biometric unlock explains a phone without biometrics', (
    tester,
  ) async {
    seedFinishedOwner(pin: '1234');
    final app = AppHarness(tester)..biometrics.available = false;
    await app.launch();
    await app.enterPin('1234');
    await app.tapText('Settings');

    expect(find.textContaining('Not available on this device'), findsOneWidget);
    await app.close();
  });

  testWidgets('biometric unlock turns on only after confirmation', (
    tester,
  ) async {
    seedFinishedOwner(pin: '1234');
    final app = AppHarness(tester);
    await app.launch();
    await app.enterPin('1234');
    await app.tapText('Settings');
    bool isOn() => tester
        .widget<SwitchListTile>(
          find.widgetWithText(SwitchListTile, 'Biometric unlock'),
        )
        .value;

    await app.tapText('Biometric unlock');
    expect(isOn(), isFalse);

    app.biometrics.succeeds = true;
    await app.tapText('Biometric unlock');
    expect(isOn(), isTrue);
    await app.close();
  });

  testWidgets('Lock after is chosen from four options and kept', (
    tester,
  ) async {
    seedFinishedOwner(pin: '1234');
    final app = AppHarness(tester);
    await app.launch();
    await app.enterPin('1234');
    await app.tapText('Settings');

    await app.tapText('Lock after');
    expect(find.text('Immediately'), findsOneWidget);
    expect(find.text('15 minutes'), findsOneWidget);
    await app.tapText('5 minutes');

    expect(find.textContaining('5 minutes\n'), findsOneWidget);
    await app.close();
  });
}
