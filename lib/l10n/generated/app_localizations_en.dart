// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Helbawy Hub';

  @override
  String get pageNotFound => 'Page not found';

  @override
  String get goHome => 'Go home';

  @override
  String get viewAll => 'View All';

  @override
  String get tagline => 'Everything you want to keep, review and grow.';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get lockNow => 'Lock now';

  @override
  String get tabHome => 'Home';

  @override
  String get tabSettings => 'Settings';

  @override
  String get loading => 'Loading your memories';

  @override
  String get homeEmptyTitle => 'Nothing here yet';

  @override
  String get homeEmptyBody =>
      'Your memory hub is empty. Start with one certificate, note, skill, goal or topic.';

  @override
  String get errTitle => 'Could not open your memories';

  @override
  String get errBody =>
      'Something went wrong while reading this device. Try again, or reset the app if it keeps happening.';

  @override
  String get retry => 'Try again';

  @override
  String get resetApp => 'Reset app';

  @override
  String get cancel => 'Cancel';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsDesc =>
      'Make the app yours. Everything stays on this device.';

  @override
  String get secAppearance => '// appearance';

  @override
  String get theme => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get language => 'Language';

  @override
  String get langSystem => 'System';

  @override
  String get phoneDark => 'dark';

  @override
  String get phoneLight => 'light';

  @override
  String get phoneEn => 'English';

  @override
  String get phoneAr => 'Arabic';

  @override
  String get secPrivacy => '// privacy';

  @override
  String get appLock => 'App lock';

  @override
  String get appLockHelp => 'Ask for a PIN when the app opens.';

  @override
  String get biometric => 'Biometric unlock';

  @override
  String get bioHelp =>
      'Use your fingerprint or face. The PIN stays as a fallback.';

  @override
  String get bioUnavailable =>
      'Not available on this device. Add a fingerprint in your phone settings first.';

  @override
  String get bioNeedsPin => 'Turn on app lock first.';

  @override
  String get changePin => 'Change PIN';

  @override
  String get lockAfter => 'Lock after';

  @override
  String get lockAfterNow => 'Immediately';

  @override
  String get lockAfter1 => '1 minute';

  @override
  String get lockAfter5 => '5 minutes';

  @override
  String get lockAfter15 => '15 minutes';

  @override
  String get lockAfterHelp =>
      'How long the app can stay in the background before it asks again.';

  @override
  String get lockAfterNeedsPin => 'Turn on app lock to choose this.';

  @override
  String get pinEnter => 'Enter your PIN';

  @override
  String get pinNew => 'Choose a new PIN';

  @override
  String get pinConfirm => 'Confirm your PIN';

  @override
  String get pinCurrent => 'Enter your current PIN';

  @override
  String get pinCurrentOff => 'Enter your PIN to turn app lock off.';

  @override
  String get pinCurrentChange => 'Enter your PIN to change it.';

  @override
  String get lockDesc => 'Your memories are locked.';

  @override
  String get pinSetupDesc => 'Four digits you will remember.';

  @override
  String get pinMismatch => 'The PINs did not match. Start again.';

  @override
  String get bioFailed => 'Fingerprint not recognised. Enter your PIN instead.';

  @override
  String get forgotPin => 'Forgot PIN?';

  @override
  String get forgotTitle => 'Forgot your PIN?';

  @override
  String get forgotConfirm => 'Reset the app';

  @override
  String get useBio => 'Use fingerprint';

  @override
  String get delDigit => 'Delete last digit';

  @override
  String get resetTitle => 'Reset the app?';

  @override
  String get resetBody =>
      'This deletes every certificate, note, skill, goal and topic on this device. It cannot be undone.';

  @override
  String get resetConfirm => 'Delete everything';

  @override
  String get wLangTitle => 'Choose your language';

  @override
  String get wLangBody => 'You can change it later in Settings.';

  @override
  String get wThemeTitle => 'Choose your theme';

  @override
  String get wThemeBody => 'Light, dark, or follow your phone.';

  @override
  String get wLockTitle => 'Keep it private';

  @override
  String get wLockBody =>
      'Turn on a PIN, and a fingerprint if you like. You can skip this and do it later.';

  @override
  String get wNoAccount =>
      'No account. No sign-in. Everything stays on this device.';

  @override
  String get wStart => 'Get started';

  @override
  String get wPinSet => 'PIN is set';

  @override
  String get toastPinB => 'The app will ask for it when it opens.';

  @override
  String get toastLockOffB => 'The app opens without a PIN now.';

  @override
  String get toastResetB => 'Every item was removed from this device.';

  @override
  String get toastLockAfterB => 'Auto-lock updated.';

  @override
  String get homeTitle => 'Your memory';

  @override
  String get pinWrong => 'That PIN is not right. Try again.';

  @override
  String get forgotBody =>
      'There is no account and no recovery. The only way back in is to reset the app. This erases everything on this device.';

  @override
  String get couldNotSave => 'Could not save. Try again.';

  @override
  String triesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tries left.',
      one: '1 try left.',
    );
    return '$_temp0';
  }

  @override
  String lockedOut(String time) {
    return 'Too many attempts. Try again in $time';
  }

  @override
  String followingPhone(String value) {
    return 'Following your phone: $value';
  }

  @override
  String pinProgress(int count, int total) {
    return '$count / $total digits entered';
  }

  @override
  String welcomeStep(int step, int total) {
    return 'Step $step of $total';
  }
}
