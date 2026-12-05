import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// The application title shown in the browser tab and window
  ///
  /// In en, this message translates to:
  /// **'Helbawy Hub'**
  String get appTitle;

  /// Message shown when the requested URL does not match any route
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFound;

  /// Button label that navigates back to the home page
  ///
  /// In en, this message translates to:
  /// **'Go home'**
  String get goHome;

  /// Link next to a section title that opens the full list
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// Design string "tagline" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Everything you want to keep, review and grow.'**
  String get tagline;

  /// Design string "back" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Design string "next" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// Design string "lockNow" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Lock now'**
  String get lockNow;

  /// Design string "tabHome" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// Design string "tabSettings" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// Design string "loading" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Loading your memories'**
  String get loading;

  /// Design string "homeEmptyTitle" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get homeEmptyTitle;

  /// Design string "homeEmptyBody" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Your memory hub is empty. Start with one certificate, note, skill, goal or topic.'**
  String get homeEmptyBody;

  /// Design string "errTitle" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Could not open your memories'**
  String get errTitle;

  /// Design string "errBody" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while reading this device. Try again, or reset the app if it keeps happening.'**
  String get errBody;

  /// Design string "retry" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// Design string "resetApp" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Reset app'**
  String get resetApp;

  /// Design string "cancel" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Design string "settingsTitle" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Design string "settingsDesc" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Make the app yours. Everything stays on this device.'**
  String get settingsDesc;

  /// Design string "secAppearance" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'// appearance'**
  String get secAppearance;

  /// Design string "theme" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// Design string "themeLight" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Design string "themeDark" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Design string "themeSystem" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Design string "language" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Design string "langSystem" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get langSystem;

  /// Design string "phoneDark" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'dark'**
  String get phoneDark;

  /// Design string "phoneLight" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'light'**
  String get phoneLight;

  /// Design string "phoneEn" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get phoneEn;

  /// Design string "phoneAr" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get phoneAr;

  /// Design string "secPrivacy" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'// privacy'**
  String get secPrivacy;

  /// Design string "appLock" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// Design string "appLockHelp" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Ask for a PIN when the app opens.'**
  String get appLockHelp;

  /// Design string "biometric" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock'**
  String get biometric;

  /// Design string "bioHelp" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint or face. The PIN stays as a fallback.'**
  String get bioHelp;

  /// Design string "bioUnavailable" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Not available on this device. Add a fingerprint in your phone settings first.'**
  String get bioUnavailable;

  /// Design string "bioNeedsPin" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Turn on app lock first.'**
  String get bioNeedsPin;

  /// Design string "changePin" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePin;

  /// Design string "lockAfter" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Lock after'**
  String get lockAfter;

  /// Design string "lockAfterNow" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get lockAfterNow;

  /// Design string "lockAfter1" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'1 minute'**
  String get lockAfter1;

  /// Design string "lockAfter5" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'5 minutes'**
  String get lockAfter5;

  /// Design string "lockAfter15" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'15 minutes'**
  String get lockAfter15;

  /// Design string "lockAfterHelp" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'How long the app can stay in the background before it asks again.'**
  String get lockAfterHelp;

  /// Design string "lockAfterNeedsPin" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Turn on app lock to choose this.'**
  String get lockAfterNeedsPin;

  /// Design string "pinEnter" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get pinEnter;

  /// Design string "pinNew" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Choose a new PIN'**
  String get pinNew;

  /// Design string "pinConfirm" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Confirm your PIN'**
  String get pinConfirm;

  /// Design string "pinCurrent" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Enter your current PIN'**
  String get pinCurrent;

  /// Design string "pinCurrentOff" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN to turn app lock off.'**
  String get pinCurrentOff;

  /// Design string "pinCurrentChange" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN to change it.'**
  String get pinCurrentChange;

  /// Design string "lockDesc" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Your memories are locked.'**
  String get lockDesc;

  /// Design string "pinSetupDesc" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Four digits you will remember.'**
  String get pinSetupDesc;

  /// Design string "pinMismatch" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'The PINs did not match. Start again.'**
  String get pinMismatch;

  /// Design string "bioFailed" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Fingerprint not recognised. Enter your PIN instead.'**
  String get bioFailed;

  /// Design string "forgotPin" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN?'**
  String get forgotPin;

  /// Design string "forgotTitle" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Forgot your PIN?'**
  String get forgotTitle;

  /// Design string "forgotConfirm" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Reset the app'**
  String get forgotConfirm;

  /// Design string "useBio" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint'**
  String get useBio;

  /// Design string "delDigit" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Delete last digit'**
  String get delDigit;

  /// Design string "resetTitle" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Reset the app?'**
  String get resetTitle;

  /// Design string "resetBody" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'This deletes every certificate, note, skill, goal and topic on this device. It cannot be undone.'**
  String get resetBody;

  /// Design string "resetConfirm" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get resetConfirm;

  /// Design string "wLangTitle" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get wLangTitle;

  /// Design string "wLangBody" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'You can change it later in Settings.'**
  String get wLangBody;

  /// Design string "wThemeTitle" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Choose your theme'**
  String get wThemeTitle;

  /// Design string "wThemeBody" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Light, dark, or follow your phone.'**
  String get wThemeBody;

  /// Design string "wLockTitle" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Keep it private'**
  String get wLockTitle;

  /// Design string "wLockBody" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Turn on a PIN, and a fingerprint if you like. You can skip this and do it later.'**
  String get wLockBody;

  /// Design string "wNoAccount" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'No account. No sign-in. Everything stays on this device.'**
  String get wNoAccount;

  /// Design string "wStart" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get wStart;

  /// Design string "wPinSet" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'PIN is set'**
  String get wPinSet;

  /// Design string "toastPinB" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'The app will ask for it when it opens.'**
  String get toastPinB;

  /// Design string "toastLockOffB" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'The app opens without a PIN now.'**
  String get toastLockOffB;

  /// Design string "toastResetB" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Every item was removed from this device.'**
  String get toastResetB;

  /// Design string "toastLockAfterB" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Auto-lock updated.'**
  String get toastLockAfterB;

  /// Design string "homeTitle" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Your memory'**
  String get homeTitle;

  /// Design string "pinWrong" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'That PIN is not right. Try again.'**
  String get pinWrong;

  /// Design string "forgotBody" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'There is no account and no recovery. The only way back in is to reset the app. This erases everything on this device.'**
  String get forgotBody;

  /// Design string "couldNotSave" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Could not save. Try again.'**
  String get couldNotSave;

  /// Design string "triesLeft" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 try left.} other{{count} tries left.}}'**
  String triesLeft(int count);

  /// Design string "lockedOut" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {time}'**
  String lockedOut(String time);

  /// Design string "followingPhone" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Following your phone: {value}'**
  String followingPhone(String value);

  /// Design string "pinProgress" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'{count} / {total} digits entered'**
  String pinProgress(int count, int total);

  /// Design string "welcomeStep" of the welcome, lock, home and settings screens
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String welcomeStep(int step, int total);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
