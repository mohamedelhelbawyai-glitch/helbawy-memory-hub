import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:my_hub/app/widgets/privacy_cover.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

const _lockTitle = 'Enter your PIN';
const _home = 'Nothing here yet';

void main() {
  Future<AppHarness> launchLocked(
    WidgetTester tester, {
    bool biometric = false,
    int lockAfterMinutes = 1,
  }) async {
    seedFinishedOwner(
      pin: '1234',
      biometric: biometric,
      lockAfterMinutes: lockAfterMinutes,
    );
    final app = AppHarness(tester);
    await app.launch();
    return app;
  }

  testWidgets('turning the lock on asks for the PIN twice', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    await app.launch();
    await app.tapText('Settings');

    await app.tapText('App lock');
    expect(find.text('Choose a new PIN'), findsOneWidget);
    await app.enterPin('1234');
    expect(find.text('Confirm your PIN'), findsOneWidget);
    await app.enterPin('4321');
    expect(find.text('The PINs did not match. Start again.'), findsOneWidget);
    expect(find.text('Choose a new PIN'), findsOneWidget);

    await app.enterPin('1234');
    await app.enterPin('1234');
    expect(find.text('Change PIN'), findsOneWidget);
    expect(app.privacy.isHidden, isTrue);
    await app.close();
  });

  testWidgets('a locked app shows no data until the right PIN', (tester) async {
    final app = await launchLocked(tester);

    expect(find.text(_lockTitle), findsOneWidget);
    expect(find.text(_home), findsNothing);
    await app.enterPin('1234');
    expect(find.text(_home), findsOneWidget);
    await app.close();
  });

  testWidgets('the back button cannot leave the lock screen', (tester) async {
    final app = await launchLocked(tester);
    await app.enterPin('1234');
    await app.tap(find.byTooltip('Lock now'));

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text(_lockTitle), findsOneWidget);
    expect(find.text(_home), findsNothing);
    await app.close();
  });

  testWidgets('navigating while locked brings the lock back on top', (
    tester,
  ) async {
    final app = await launchLocked(tester);

    GoRouter.of(tester.element(find.text(_lockTitle))).go('/settings');
    await tester.pumpAndSettle();

    expect(find.text(_lockTitle), findsOneWidget);
    expect(find.text('Change PIN'), findsNothing);
    await app.close();
  });

  testWidgets('five wrong PINs start a wait that survives a restart', (
    tester,
  ) async {
    final app = await launchLocked(tester);

    await app.enterPin('0000');
    expect(
      find.text('That PIN is not right. Try again. 4 tries left.'),
      findsOneWidget,
    );
    for (var attempt = 2; attempt <= 5; attempt++) {
      await app.enterPin('0000');
    }
    expect(find.text('Too many attempts. Try again in 00:30'), findsOneWidget);
    await app.enterPin('1234');
    expect(find.text(_lockTitle), findsOneWidget);

    app.clock.advance(const Duration(seconds: 10));
    await app.launch();
    expect(find.text('Too many attempts. Try again in 00:20'), findsOneWidget);

    await app.wait(const Duration(seconds: 20));
    await app.enterPin('1234');
    expect(find.text(_home), findsOneWidget);
    await app.close();
  });

  testWidgets('returning after "Lock after" locks, then restores the screen', (
    tester,
  ) async {
    final app = await launchLocked(tester);
    await app.enterPin('1234');
    await app.tapText('Settings');

    await app.background(const Duration(seconds: 59));
    expect(find.text(_lockTitle), findsNothing);

    await app.background(const Duration(minutes: 1));
    expect(find.text(_lockTitle), findsOneWidget);
    expect(find.byType(PrivacyCover), findsNothing);

    await app.enterPin('1234');
    expect(find.text('Change PIN'), findsOneWidget);
    await app.close();
  });

  testWidgets('"Immediately" locks on any trip to the background', (
    tester,
  ) async {
    final app = await launchLocked(tester, lockAfterMinutes: 0);
    await app.enterPin('1234');

    await app.background(Duration.zero);

    expect(find.text(_lockTitle), findsOneWidget);
    await app.close();
  });

  testWidgets('an open dialog is hidden by the lock and comes back', (
    tester,
  ) async {
    final app = await launchLocked(tester);
    await app.enterPin('1234');
    await app.tapText('Settings');
    await app.tapText('Lock after');

    await app.background(const Duration(minutes: 2));
    expect(find.text(_lockTitle), findsOneWidget);
    expect(find.text('15 minutes'), findsNothing);

    await app.enterPin('1234');
    expect(find.text('15 minutes'), findsOneWidget);
    await app.close();
  });

  testWidgets('the biometric prompt opens by itself and unlocks', (
    tester,
  ) async {
    seedFinishedOwner(pin: '1234', biometric: true);
    final app = AppHarness(tester)..biometrics.succeeds = true;

    await app.launch();

    expect(app.biometrics.prompts, 1);
    expect(find.text(_home), findsOneWidget);
    await app.close();
  });

  testWidgets('after a cancelled biometric the PIN still works', (
    tester,
  ) async {
    final app = await launchLocked(tester, biometric: true);

    expect(app.biometrics.prompts, 1);
    expect(
      find.text('Fingerprint not recognised. Enter your PIN instead.'),
      findsOneWidget,
    );
    await app.enterPin('1234');
    expect(find.text(_home), findsOneWidget);
    await app.close();
  });

  testWidgets('changing the PIN needs the current one', (tester) async {
    final app = await launchLocked(tester);
    await app.enterPin('1234');
    await app.tapText('Settings');

    await app.tapText('Change PIN');
    expect(find.text('Enter your PIN to change it.'), findsOneWidget);
    await app.enterPin('1234');
    await app.enterPin('5678');
    await app.enterPin('5678');

    await app.launch();
    await app.enterPin('5678');
    expect(find.text(_home), findsOneWidget);
    await app.close();
  });

  testWidgets('turning the lock off needs the PIN and drops biometrics', (
    tester,
  ) async {
    final app = await launchLocked(tester, biometric: true);
    await app.enterPin('1234');
    await app.tapText('Settings');

    await app.tapText('App lock');
    await app.tapText('Cancel');
    expect(find.text('Change PIN'), findsOneWidget);

    await app.tapText('App lock');
    await app.enterPin('1234');

    expect(find.text('Change PIN'), findsNothing);
    expect(find.text('Turn on app lock first.'), findsOneWidget);
    expect(app.privacy.isHidden, isFalse);
    await app.close();
  });

  testWidgets('a forgotten PIN can only be reset, which erases all', (
    tester,
  ) async {
    final app = await launchLocked(tester);

    await app.tapText('Forgot PIN?');
    expect(
      find.textContaining('unless you restore a backup afterwards.'),
      findsOneWidget,
    );
    await app.tapText('Cancel');
    expect(find.text(_lockTitle), findsOneWidget);

    await app.tapText('Forgot PIN?');
    await app.tapText('Reset the app');

    expect(find.text('Choose your language'), findsOneWidget);
    expect(app.privacy.isHidden, isFalse);
    await app.close();
  });

  testWidgets('unreadable lock data keeps the app closed until reset', (
    tester,
  ) async {
    seedStorage(
      preferences: {
        'installed': true,
        'welcomeFinished': true,
        'lockEnabled': true,
      },
    );
    final app = AppHarness(tester)..marker.isPresent = true;
    await app.launch();

    expect(find.text('Try again'), findsWidgets);
    expect(find.text(_home), findsNothing);
    await app.tapText('Try again');
    expect(find.text(_home), findsNothing);

    await app.tapText('Reset app');
    await app.tapText('Delete everything');
    expect(find.text('Choose your language'), findsOneWidget);
    await app.close();
  });
}
