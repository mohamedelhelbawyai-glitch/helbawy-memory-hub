import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/app/widgets/privacy_cover.dart';
import 'package:my_hub/shared/blocs/app_lock/app_lock_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

const _lockTitle = 'Enter your PIN';
const _home = 'Nothing here yet';

void main() {
  Future<AppHarness> unlocked(
    WidgetTester tester, {
    int lockAfterMinutes = 1,
  }) async {
    seedFinishedOwner(pin: '1234', lockAfterMinutes: lockAfterMinutes);
    final app = AppHarness(tester);
    await app.launch();
    await app.enterPin('1234');
    return app;
  }

  testWidgets('unreadable settings can be retried while the lock is on', (
    tester,
  ) async {
    seedFinishedOwner(pin: '1234');
    (await SharedPreferences.getInstance()).setInt('themeMode', 7);
    final app = AppHarness(tester);
    await app.launch();

    expect(find.byType(PrivacyCover), findsNothing);
    expect(find.text('Try again').hitTestable(), findsWidgets);
    await app.close();
  });

  testWidgets('unlocking closes a dialog above the lock, then the lock', (
    tester,
  ) async {
    final app = await unlocked(tester);
    await app.tap(find.byTooltip('Lock now'));
    await app.tapText('Forgot PIN?');

    tester
        .element(find.text('Reset the app'))
        .read<AppLockBloc>()
        .add(const AppLockUnlockEvent());
    await tester.pumpAndSettle();

    expect(find.text(_lockTitle), findsNothing);
    expect(find.text('Reset the app'), findsNothing);
    expect(find.text(_home), findsOneWidget);
    await app.close();
  });

  testWidgets('a PIN being saved cannot be cancelled', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    await app.launch();
    await app.tapText('Settings');
    await app.tapText('App lock');
    await app.enterPin('1234');
    app.hasher.hold = Completer<void>();
    await app.enterPin('1234');

    await app.tapText('Cancel');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Confirm your PIN'), findsOneWidget);

    app.hasher.hold!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Change PIN'), findsOneWidget);
    await app.close();
  });

  testWidgets('a PIN check that ends under the lock continues afterwards', (
    tester,
  ) async {
    final app = await unlocked(tester, lockAfterMinutes: 0);
    await app.tapText('Settings');
    await app.tapText('Change PIN');
    final hold = app.hasher.hold = Completer<void>();
    await app.enterPin('1234');
    await app.background(Duration.zero);

    app.hasher.hold = null;
    hold.complete();
    await tester.pumpAndSettle();
    expect(find.text(_lockTitle), findsOneWidget);

    await app.enterPin('1234');
    expect(find.text('Choose a new PIN'), findsOneWidget);
    await app.close();
  });

  testWidgets('a short trip away does not cancel turning the lock off', (
    tester,
  ) async {
    final app = await unlocked(tester);
    await app.tapText('Settings');
    await app.tapText('App lock');
    await app.background(const Duration(seconds: 10));

    await app.enterPin('1234');

    expect(find.text('Change PIN'), findsNothing);
    expect(find.text('The app opens without a PIN now.'), findsOneWidget);
    await app.close();
  });

  testWidgets('removed biometrics leave only the PIN', (tester) async {
    seedFinishedOwner(pin: '1234', biometric: true);
    final app = AppHarness(tester)..biometrics.available = false;
    await app.launch();

    expect(app.biometrics.prompts, 0);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.label == 'Use fingerprint',
      ),
      findsNothing,
    );
    await app.enterPin('1234');
    expect(find.text(_home), findsOneWidget);
    await app.close();
  });

  testWidgets('closing mid-welcome starts it again, behind any new PIN', (
    tester,
  ) async {
    emptyStorage();
    final app = AppHarness(tester);
    await app.launch();
    await app.tapText('Next');
    await app.tapText('Next');
    await app.tapText('App lock');
    await app.enterPin('1234');
    await app.enterPin('1234');

    await app.launch();
    expect(find.text(_lockTitle), findsOneWidget);
    await app.enterPin('1234');

    expect(find.text('Step 1 of 3'), findsOneWidget);
    await app.close();
  });

  for (final lockAfterMinutes in [0, 1]) {
    testWidgets('a PIN check ending in the background waits for the lock '
        '(lock after $lockAfterMinutes)', (tester) async {
      final app = await unlocked(tester, lockAfterMinutes: lockAfterMinutes);
      await app.tapText('Settings');
      await app.tapText('App lock');
      final hold = app.hasher.hold = Completer<void>();
      await app.enterPin('1234');
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump();
      app.hasher.hold = null;
      hold.complete();
      // The check finishes, but a hidden app draws no frame.
      await tester.idle();
      app.clock.advance(const Duration(minutes: 30));
      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
      expect(find.text(_lockTitle), findsOneWidget);

      await app.enterPin('1234');
      expect(find.text('Change PIN'), findsNothing);
      expect(find.text('Enter your current PIN'), findsNothing);
      await app.close();
    });
  }

  testWidgets('a reset closes a PIN screen open over the welcome', (
    tester,
  ) async {
    emptyStorage();
    final app = AppHarness(tester);
    await app.launch();
    await app.tapText('Next');
    await app.tapText('Next');
    await app.tapText('App lock');
    await app.enterPin('1234');
    await app.enterPin('1234');
    await app.dismissSnackBar();
    await app.tapText('App lock');
    await app.background(const Duration(minutes: 2));

    await app.tapText('Forgot PIN?');
    await app.tapText('Reset the app');

    expect(find.text('Enter your current PIN'), findsNothing);
    expect(find.text('Step 1 of 3'), findsOneWidget);
    await app.close();
  });

  testWidgets('a reset during the welcome starts it again', (tester) async {
    emptyStorage();
    final app = AppHarness(tester);
    await app.launch();
    await app.tapText('Next');
    await app.tapText('Next');
    await app.tapText('App lock');
    await app.enterPin('1234');
    await app.enterPin('1234');
    await app.dismissSnackBar();
    await app.background(const Duration(minutes: 2));

    await app.tapText('Forgot PIN?');
    await app.tapText('Reset the app');

    expect(find.text('Step 1 of 3'), findsOneWidget);
    await app.close();
  });
}
