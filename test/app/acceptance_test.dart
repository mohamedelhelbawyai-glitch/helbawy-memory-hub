import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/app_lock/presentation/widgets/pin_dots.dart';
import 'package:my_hub/features/welcome/presentation/widgets/welcome_step_indicator.dart';
import 'package:my_hub/handlers/preferences_handler.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/widgets/logo_mark.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

class _FullDisk extends PreferencesHandler {
  const _FullDisk();

  @override
  Future<void> writeString(String key, String value) async =>
      throw Exception('full');
}

void main() {
  void usePhone(
    WidgetTester tester, {
    String language = 'en',
    Brightness brightness = Brightness.light,
  }) {
    tester.platformDispatcher
      ..localesTestValue = [Locale(language)]
      ..platformBrightnessTestValue = brightness;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
  }

  Finder switchTile(String title) => find.widgetWithText(SwitchListTile, title);

  SwitchListTile tile(WidgetTester tester, String title) =>
      tester.widget<SwitchListTile>(switchTile(title));

  /// The filled shape must be the one furthest to the right.
  void expectStartsOnTheRight(WidgetTester tester, Type owner) {
    final shapes = find.descendant(
      of: find.byType(owner),
      matching: find.byType(Container),
    );
    final centers = [
      for (var index = 0; index < shapes.evaluate().length; index++)
        tester.getCenter(shapes.at(index)).dx,
    ];
    expect(centers.first, greaterThan(centers.last));
  }

  for (final language in ['en', 'ar']) {
    testWidgets('Home and Settings show everything specified ($language)', (
      tester,
    ) async {
      usePhone(tester, language: language);
      final l10n = lookupAppLocalizations(Locale(language));
      seedFinishedOwner();
      final app = AppHarness(tester);
      await app.launch();

      expect(find.byType(LogoMark), findsOneWidget);
      for (final text in [
        l10n.appTitle,
        'ls ~/memory',
        l10n.homeTitle,
        l10n.tagline,
        l10n.homeEmptyTitle,
        l10n.homeEmptyBody,
        l10n.certTitle,
        l10n.notesTitle,
        l10n.tabHome,
        l10n.tabSettings,
      ]) {
        expect(find.textContaining(text), findsWidgets, reason: text);
      }

      await app.tapText(l10n.tabSettings);
      for (final text in [
        l10n.secAppearance,
        l10n.theme,
        l10n.language,
        l10n.secPrivacy,
        l10n.appLock,
        l10n.biometric,
        l10n.lockAfter,
      ]) {
        expect(
          find.textContaining(text, skipOffstage: false),
          findsWidgets,
          reason: text,
        );
      }
      expect(find.text(l10n.changePin), findsNothing);
      expect(tile(tester, l10n.biometric).onChanged, isNull);
      await app.close();
    });
  }

  testWidgets('a first launch follows a dark phone', (tester) async {
    usePhone(tester, brightness: Brightness.dark);
    emptyStorage();
    final app = AppHarness(tester);
    await app.launch();

    final context = tester.element(find.text('Choose your language'));
    expect(Theme.of(context).brightness, Brightness.dark);
    await app.close();
  });

  testWidgets('the lock, its dialog and the status bar are dark when chosen', (
    tester,
  ) async {
    usePhone(tester, brightness: Brightness.dark);
    seedFinishedOwner(pin: '1234');
    final app = AppHarness(tester);
    await app.launch();
    Brightness themeAt(String text) =>
        Theme.of(tester.element(find.text(text))).brightness;

    expect(themeAt('Enter your PIN'), Brightness.dark);
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);
    await app.tapText('Forgot PIN?');
    expect(themeAt('Reset the app'), Brightness.dark);
    await app.close();
  });

  testWidgets('a phone without biometrics cannot switch them on', (
    tester,
  ) async {
    seedFinishedOwner(pin: '1234');
    final app = AppHarness(tester)..biometrics.available = false;
    await app.launch();
    await app.enterPin('1234');
    await app.tapText('Settings');

    expect(tile(tester, 'Biometric unlock').onChanged, isNull);
    await app.close();
  });

  testWidgets('Lock after and biometric unlock survive a restart', (
    tester,
  ) async {
    seedFinishedOwner(pin: '1234');
    final app = AppHarness(tester)..biometrics.succeeds = true;
    await app.launch();
    await app.enterPin('1234');
    await app.tapText('Settings');
    await app.tapText('Lock after');
    await app.tapText('5 minutes');
    await app.dismissSnackBar();
    await app.tapText('Biometric unlock');

    await app.launch();
    await app.tapText('Settings');

    expect(find.textContaining('5 minutes\n'), findsOneWidget);
    expect(tile(tester, 'Biometric unlock').value, isTrue);
    await app.close();
  });

  testWidgets('a biometric can turn the lock off', (tester) async {
    seedFinishedOwner(pin: '1234', biometric: true);
    final app = AppHarness(tester);
    await app.launch();
    await app.enterPin('1234');
    await app.tapText('Settings');
    await app.tapText('App lock');

    app.biometrics.succeeds = true;
    await app.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.label == 'Use fingerprint',
      ),
    );

    expect(find.text('Change PIN'), findsNothing);
    expect(tile(tester, 'Biometric unlock').value, isFalse);
    await app.close();
  });

  testWidgets('cancelling PIN setup leaves the lock off', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    await app.launch();
    await app.tapText('Settings');
    await app.tapText('App lock');
    await app.enterPin('1234');

    await app.tapText('Cancel');

    expect(tile(tester, 'App lock').value, isFalse);
    expect(await const FlutterSecureStorage().readAll(), isEmpty);
    await app.close();
  });

  testWidgets('a reset erases everything and stays erased', (tester) async {
    seedFinishedOwner(pin: '1234', biometric: true, lockAfterMinutes: 15);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('themeMode', 'dark');
    await preferences.setString('language', 'arabic');
    final app = AppHarness(tester);
    await app.launch();
    final arabic = lookupAppLocalizations(const Locale('ar'));

    await app.tapText(arabic.forgotPin);
    await app.tapText(arabic.forgotConfirm);

    expect(await const FlutterSecureStorage().readAll(), isEmpty);
    expect(preferences.getKeys(), {'installed'});
    await app.launch();
    expect(find.text('Step 1 of 3'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('Step 1 of 3'))).brightness,
      Brightness.light,
    );
    await app.close();
  });

  testWidgets('a change that cannot be saved is reported', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester)..preferences = const _FullDisk();
    await app.launch();
    await app.tapText('Settings');

    await app.tapText('Dark');

    expect(
      find.text(lookupAppLocalizations(const Locale('en')).couldNotSave),
      findsOneWidget,
    );
    await app.close();
  });

  testWidgets('Arabic step marks and PIN dots fill from the right', (
    tester,
  ) async {
    usePhone(tester, language: 'ar');
    emptyStorage();
    final app = AppHarness(tester);
    await app.launch();
    final l10n = lookupAppLocalizations(const Locale('ar'));
    expectStartsOnTheRight(tester, WelcomeStepIndicator);

    await app.tapText(l10n.next);
    await app.tapText(l10n.next);
    await app.tapText(l10n.appLock);
    await app.enterPin('1');

    expectStartsOnTheRight(tester, PinDots);
    await app.close();
  });
}
