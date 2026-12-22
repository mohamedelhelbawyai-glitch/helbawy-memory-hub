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
  /// **'There is no account and no recovery. The only way back in is to reset the app. This erases everything on this device, unless you restore a backup afterwards.'**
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

  /// Certificates: "Certificates"
  ///
  /// In en, this message translates to:
  /// **'Certificates'**
  String get certTitle;

  /// Certificates: "Proof of what you have learned and earned."
  ///
  /// In en, this message translates to:
  /// **'Proof of what you have learned and earned.'**
  String get certTagline;

  /// Certificates: "Add certificate"
  ///
  /// In en, this message translates to:
  /// **'Add certificate'**
  String get certAdd;

  /// Certificates: "New certificate"
  ///
  /// In en, this message translates to:
  /// **'New certificate'**
  String get certNewTitle;

  /// Certificates: "No certificates yet"
  ///
  /// In en, this message translates to:
  /// **'No certificates yet'**
  String get certEmptyTitle;

  /// Certificates: "Add your first one to keep it safe."
  ///
  /// In en, this message translates to:
  /// **'Add your first one to keep it safe.'**
  String get certEmptyBody;

  /// Certificates: "Title"
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get fieldTitle;

  /// Certificates: "Issuer"
  ///
  /// In en, this message translates to:
  /// **'Issuer'**
  String get fieldIssuer;

  /// Certificates: "Issue date"
  ///
  /// In en, this message translates to:
  /// **'Issue date'**
  String get fieldIssueDate;

  /// Certificates: "Expiry date"
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get fieldExpiryDate;

  /// Certificates: "Credential ID"
  ///
  /// In en, this message translates to:
  /// **'Credential ID'**
  String get fieldCredentialId;

  /// Certificates: "Verification link"
  ///
  /// In en, this message translates to:
  /// **'Verification link'**
  String get fieldLink;

  /// Certificates: "Description"
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get fieldDescription;

  /// Certificates: "Tags"
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get fieldTags;

  /// Certificates: "Attach file"
  ///
  /// In en, this message translates to:
  /// **'Attach file'**
  String get fieldFile;

  /// Certificates: "optional"
  ///
  /// In en, this message translates to:
  /// **'optional'**
  String get fieldOptional;

  /// Certificates: "Cloud practitioner"
  ///
  /// In en, this message translates to:
  /// **'Cloud practitioner'**
  String get hintTitle;

  /// Certificates: "Example Academy"
  ///
  /// In en, this message translates to:
  /// **'Example Academy'**
  String get hintIssuer;

  /// Certificates: "What it covers, when to renew"
  ///
  /// In en, this message translates to:
  /// **'What it covers, when to renew'**
  String get hintDescription;

  /// Certificates: "Select a date"
  ///
  /// In en, this message translates to:
  /// **'Select a date'**
  String get datePick;

  /// Certificates: "Clear date"
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get dateClear;

  /// Certificates: "Add"
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get tagAdd;

  /// Certificates: "Add a tag"
  ///
  /// In en, this message translates to:
  /// **'Add a tag'**
  String get tagHint;

  /// Certificates: "Up to 8 tags."
  ///
  /// In en, this message translates to:
  /// **'Up to 8 tags.'**
  String get tagHelp;

  /// Certificates: "Remove tag"
  ///
  /// In en, this message translates to:
  /// **'Remove tag'**
  String get tagRemove;

  /// Certificates: "Attach a file from"
  ///
  /// In en, this message translates to:
  /// **'Attach a file from'**
  String get attachFrom;

  /// Certificates: "PDF, JPG or PNG, up to 20 MB."
  ///
  /// In en, this message translates to:
  /// **'PDF, JPG or PNG, up to 20 MB.'**
  String get attachHelp;

  /// Certificates: "Files"
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get sourceFiles;

  /// Certificates: "Gallery"
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get sourceGallery;

  /// Certificates: "Camera"
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get sourceCamera;

  /// Certificates: "Replace"
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get fileReplace;

  /// Certificates: "Remove file"
  ///
  /// In en, this message translates to:
  /// **'Remove file'**
  String get fileRemove;

  /// Certificates: "This file is larger than 20 MB. Choose a smaller one."
  ///
  /// In en, this message translates to:
  /// **'This file is larger than 20 MB. Choose a smaller one.'**
  String get fileTooLarge;

  /// Certificates: "Only PDF, JPG and PNG files can be attached."
  ///
  /// In en, this message translates to:
  /// **'Only PDF, JPG and PNG files can be attached.'**
  String get fileBadType;

  /// Certificates: "No file attached"
  ///
  /// In en, this message translates to:
  /// **'No file attached'**
  String get fileNone;

  /// Certificates: "File preview"
  ///
  /// In en, this message translates to:
  /// **'File preview'**
  String get filePreview;

  /// Certificates: "Share file"
  ///
  /// In en, this message translates to:
  /// **'Share file'**
  String get fileShare;

  /// Certificates: "Open link"
  ///
  /// In en, this message translates to:
  /// **'Open link'**
  String get linkOpen;

  /// Certificates: "Save"
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Certificates: "Add a title to save this."
  ///
  /// In en, this message translates to:
  /// **'Add a title to save this.'**
  String get titleRequired;

  /// Certificates: "Add an issuer to save this."
  ///
  /// In en, this message translates to:
  /// **'Add an issuer to save this.'**
  String get issuerRequired;

  /// Certificates: "Choose an issue date to save this."
  ///
  /// In en, this message translates to:
  /// **'Choose an issue date to save this.'**
  String get issueDateRequired;

  /// Certificates: "Expiry date must be after issue date"
  ///
  /// In en, this message translates to:
  /// **'Expiry date must be after issue date'**
  String get expiryOrder;

  /// Certificates: "Enter a link that starts with http:// or https://"
  ///
  /// In en, this message translates to:
  /// **'Enter a link that starts with http:// or https://'**
  String get badLink;

  /// Certificates: "Camera access is off. Allow it in your phone settings, or attach from Files or Gallery."
  ///
  /// In en, this message translates to:
  /// **'Camera access is off. Allow it in your phone settings, or attach from Files or Gallery.'**
  String get cameraOff;

  /// Certificates: "Could not attach this file. Try again."
  ///
  /// In en, this message translates to:
  /// **'Could not attach this file. Try again.'**
  String get attachFailed;

  /// Certificates: "This file cannot be opened."
  ///
  /// In en, this message translates to:
  /// **'This file cannot be opened.'**
  String get fileUnreadable;

  /// Certificates: "Could not open the link."
  ///
  /// In en, this message translates to:
  /// **'Could not open the link.'**
  String get linkFailed;

  /// Certificates: "Could not share the file."
  ///
  /// In en, this message translates to:
  /// **'Could not share the file.'**
  String get shareFailed;

  /// Certificates: "Close"
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get viewerClose;

  /// Certificates: "Saved"
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedTitle;

  /// Certificates: "Your changes are on this device."
  ///
  /// In en, this message translates to:
  /// **'Your changes are on this device.'**
  String get savedBody;

  /// Certificates: "Could not save"
  ///
  /// In en, this message translates to:
  /// **'Could not save'**
  String get storageFullTitle;

  /// Certificates: "This device is out of storage. Free some space, then try again."
  ///
  /// In en, this message translates to:
  /// **'This device is out of storage. Free some space, then try again.'**
  String get storageFullBody;

  /// Certificates: "Discard your changes?"
  ///
  /// In en, this message translates to:
  /// **'Discard your changes?'**
  String get discardTitle;

  /// Certificates: "What you typed here has not been saved."
  ///
  /// In en, this message translates to:
  /// **'What you typed here has not been saved.'**
  String get discardBody;

  /// Certificates: "Keep editing"
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// Certificates: "Discard"
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// Certificates: "Active"
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// Certificates: "Expiring soon"
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get statusExpiring;

  /// Certificates: "Expired"
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get statusExpired;

  /// Certificates: "No expiry"
  ///
  /// In en, this message translates to:
  /// **'No expiry'**
  String get expiryNone;

  /// Certificates: "Expires today"
  ///
  /// In en, this message translates to:
  /// **'Expires today'**
  String get expiryToday;

  /// Certificates: "This item is gone"
  ///
  /// In en, this message translates to:
  /// **'This item is gone'**
  String get goneTitle;

  /// Certificates: "It may have been deleted. Go back to the list."
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted. Go back to the list.'**
  String get goneBody;

  /// Certificates: "Back to list"
  ///
  /// In en, this message translates to:
  /// **'Back to list'**
  String get backToList;

  /// Days until a certificate expires
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{Expires in 1 day} other{Expires in {n} days}}'**
  String expiresInDays(int n);

  /// Days since a certificate expired
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{Expired 1 day ago} other{Expired {n} days ago}}'**
  String expiredDaysAgo(int n);

  /// Number of items in an area, on Home
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No items yet} one{1 item} other{{n} items}}'**
  String itemCount(int n);

  /// Page indicator of the file viewer
  ///
  /// In en, this message translates to:
  /// **'Page {n} of {total}'**
  String viewerPage(int n, int total);

  /// File size in kilobytes
  ///
  /// In en, this message translates to:
  /// **'{size} KB'**
  String fileSizeKilobytes(String size);

  /// File size in megabytes
  ///
  /// In en, this message translates to:
  /// **'{size} MB'**
  String fileSizeMegabytes(String size);

  /// Certificate edit, delete and Undo
  ///
  /// In en, this message translates to:
  /// **'Edit certificate'**
  String get certEditTitle;

  /// Certificate edit, delete and Undo
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// Certificate edit, delete and Undo
  ///
  /// In en, this message translates to:
  /// **'Edit this item'**
  String get editAction;

  /// Certificate edit, delete and Undo
  ///
  /// In en, this message translates to:
  /// **'Delete this item'**
  String get deleteAction;

  /// Certificate edit, delete and Undo
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get swipeDelete;

  /// Certificate edit, delete and Undo
  ///
  /// In en, this message translates to:
  /// **'Move to Recently Deleted?'**
  String get deleteTitle;

  /// Certificate edit, delete and Undo
  ///
  /// In en, this message translates to:
  /// **'Move to Recently Deleted'**
  String get deleteConfirm;

  /// Certificate edit, delete and Undo
  ///
  /// In en, this message translates to:
  /// **'You can restore it from Settings, Recently Deleted, for 30 days. After that it is deleted for good.'**
  String get deleteBody;

  /// Certificate edit, delete and Undo
  ///
  /// In en, this message translates to:
  /// **'Moved to Recently Deleted'**
  String get deletedMessage;

  /// Certificate edit, delete and Undo
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// Notes: "Notes"
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesTitle;

  /// Notes: "Thoughts worth keeping and coming back to."
  ///
  /// In en, this message translates to:
  /// **'Thoughts worth keeping and coming back to.'**
  String get notesTagline;

  /// Notes: "Add note"
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get notesAdd;

  /// Notes: "New note"
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get notesNewTitle;

  /// Notes: "Edit note"
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get notesEditTitle;

  /// Notes: "No notes yet"
  ///
  /// In en, this message translates to:
  /// **'No notes yet'**
  String get notesEmptyTitle;

  /// Notes: "Write your first note."
  ///
  /// In en, this message translates to:
  /// **'Write your first note.'**
  String get notesEmptyBody;

  /// Notes: "Ideas for the weekend"
  ///
  /// In en, this message translates to:
  /// **'Ideas for the weekend'**
  String get notesHintTitle;

  /// Notes: "Body"
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get fieldBody;

  /// Notes: "Write your note"
  ///
  /// In en, this message translates to:
  /// **'Write your note'**
  String get notesHintBody;

  /// Notes: "Write"
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get notesModeWrite;

  /// Notes: "Preview"
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get notesModePreview;

  /// Notes: "Type"
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get fieldType;

  /// Notes: "Idea"
  ///
  /// In en, this message translates to:
  /// **'Idea'**
  String get noteTypeIdea;

  /// Notes: "Work"
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get noteTypeWork;

  /// Notes: "Personal"
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get noteTypePersonal;

  /// Notes: "Add a title or write something to save this."
  ///
  /// In en, this message translates to:
  /// **'Add a title or write something to save this.'**
  String get noteContentRequired;

  /// Created and updated dates on the note reading view
  ///
  /// In en, this message translates to:
  /// **'Created {created} · Updated {updated}'**
  String noteDates(String created, String updated);

  /// Notes formatting toolbar: "Heading"
  ///
  /// In en, this message translates to:
  /// **'Heading'**
  String get noteFormatHeading;

  /// Notes formatting toolbar: "Bold"
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get noteFormatBold;

  /// Notes formatting toolbar: "Italic"
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get noteFormatItalic;

  /// Notes formatting toolbar: "Bulleted list"
  ///
  /// In en, this message translates to:
  /// **'Bulleted list'**
  String get noteFormatBulletList;

  /// Notes formatting toolbar: "Numbered list"
  ///
  /// In en, this message translates to:
  /// **'Numbered list'**
  String get noteFormatNumberedList;

  /// Notes formatting toolbar: "Link"
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get noteFormatLink;

  /// Notes link dialog: "Add link"
  ///
  /// In en, this message translates to:
  /// **'Add link'**
  String get noteLinkDialogTitle;

  /// Notes link dialog: "Link URL"
  ///
  /// In en, this message translates to:
  /// **'Link URL'**
  String get noteLinkUrlLabel;

  /// Notes link dialog: "Link text"
  ///
  /// In en, this message translates to:
  /// **'Link text'**
  String get noteLinkTextLabel;

  /// Notes link dialog: "Insert"
  ///
  /// In en, this message translates to:
  /// **'Insert'**
  String get noteLinkInsert;

  /// Notes draft banner: "Unsaved draft"
  ///
  /// In en, this message translates to:
  /// **'Unsaved draft'**
  String get noteDraftTitle;

  /// Notes draft banner: "Continue"
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get noteDraftContinue;

  /// Notes: "Add to favorites"
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get noteFavoriteAdd;

  /// Notes: "Remove from favorites"
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get noteFavoriteRemove;

  /// Notes multi-select count in top bar
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String notesSelectedCount(int count);

  /// Notes multi-select exit button tooltip
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get notesExitSelection;

  /// Delete dialog title for one or many notes
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{Move to Recently Deleted?} other{Move {n} notes to Recently Deleted?}}'**
  String notesDeleteManyTitle(int n);

  /// Undo snackbar message for one or many deleted notes
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{Moved to Recently Deleted} other{Moved {n} notes to Recently Deleted}}'**
  String notesDeletedManyMessage(int n);

  /// Goals section title
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goalsTitle;

  /// Goals section tagline
  ///
  /// In en, this message translates to:
  /// **'Where you are heading, with a date to aim for.'**
  String get goalsTagline;

  /// Button to add a new goal
  ///
  /// In en, this message translates to:
  /// **'Add goal'**
  String get goalsAdd;

  /// Title for the new goal creation form
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get goalsNewTitle;

  /// Title for the goal editing form
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get goalsEditTitle;

  /// Title shown when no goals exist
  ///
  /// In en, this message translates to:
  /// **'No goals yet'**
  String get goalsEmptyTitle;

  /// Message shown when no goals exist
  ///
  /// In en, this message translates to:
  /// **'Write your first goal and give it a date.'**
  String get goalsEmptyBody;

  /// Summary text for the goals tab
  ///
  /// In en, this message translates to:
  /// **'{status} · {count}'**
  String goalsTabSummary(String status, int count);

  /// Example title for a reading goal
  ///
  /// In en, this message translates to:
  /// **'Read 24 books this year'**
  String get goalsHintTitle;

  /// Label for the 'Why it matters' field
  ///
  /// In en, this message translates to:
  /// **'Why it matters'**
  String get fieldWhyItMatters;

  /// Placeholder text for the 'Why it matters' field
  ///
  /// In en, this message translates to:
  /// **'Why this goal matters to you'**
  String get goalsHintWhy;

  /// Label for the 'Area' field
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get fieldArea;

  /// Placeholder text for the 'Area' field
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get goalsHintArea;

  /// Label for the 'Target date' field
  ///
  /// In en, this message translates to:
  /// **'Target date'**
  String get fieldTargetDate;

  /// Label for the 'Status' field
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get fieldStatus;

  /// Label for the 'Milestones' field
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get fieldMilestones;

  /// Label for the 'Progress' field
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get fieldProgress;

  /// Status value: In progress
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get goalStatusInProgress;

  /// Status value: Planned
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get goalStatusPlanned;

  /// Status value: Done
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get goalStatusDone;

  /// Status value: Abandoned
  ///
  /// In en, this message translates to:
  /// **'Abandoned'**
  String get goalStatusAbandoned;

  /// Status value: Overdue
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get goalOverdue;

  /// Status value: Due today
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get goalDueToday;

  /// Text indicating days remaining until the target date
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 day left} other{{n} days left}}'**
  String goalDaysLeft(int n);

  /// Text indicating how many days a goal is overdue
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{Overdue by 1 day} other{Overdue by {n} days}}'**
  String goalOverdueBy(int n);

  /// Line showing target date and due status
  ///
  /// In en, this message translates to:
  /// **'{date} · {due}'**
  String goalTargetDateLine(String date, String due);

  /// Line showing area and target date
  ///
  /// In en, this message translates to:
  /// **'{area} · {date}'**
  String goalAreaAndDate(String area, String date);

  /// Text shown when a field has no value
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get goalNoValue;

  /// Progress percentage display
  ///
  /// In en, this message translates to:
  /// **'{progress}%'**
  String goalPercent(int progress);

  /// Hint for setting progress by dragging
  ///
  /// In en, this message translates to:
  /// **'Drag to set progress in steps of 5%.'**
  String get goalProgressHelp;

  /// Text indicating progress is determined by milestones
  ///
  /// In en, this message translates to:
  /// **'Set by your milestones'**
  String get goalProgressByMilestones;

  /// Milestone completion count
  ///
  /// In en, this message translates to:
  /// **'{done} / {total} done'**
  String goalMilestonesDone(int done, int total);

  /// Summary of milestones and progress
  ///
  /// In en, this message translates to:
  /// **'{done} / {total} done · Progress {progress}%'**
  String goalMilestonesSummary(int done, int total, int progress);

  /// Message when a goal is reached
  ///
  /// In en, this message translates to:
  /// **'Goal reached. Nice work.'**
  String get goalReached;

  /// Message when a goal is set aside
  ///
  /// In en, this message translates to:
  /// **'You set this goal aside.'**
  String get goalSetAside;

  /// Message when no milestones exist for a goal
  ///
  /// In en, this message translates to:
  /// **'No milestones yet. Add steps to track this goal.'**
  String get goalMilestonesEmpty;

  /// Button to add a new milestone
  ///
  /// In en, this message translates to:
  /// **'Add milestone'**
  String get goalMilestoneAdd;

  /// Placeholder text for the milestone field
  ///
  /// In en, this message translates to:
  /// **'Milestone'**
  String get goalMilestoneHint;

  /// Button to move a milestone up in order
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get goalMilestoneMoveUp;

  /// Button to move a milestone down in order
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get goalMilestoneMoveDown;

  /// Button to remove a milestone
  ///
  /// In en, this message translates to:
  /// **'Remove milestone'**
  String get goalMilestoneRemove;

  /// Title for the past date warning dialog
  ///
  /// In en, this message translates to:
  /// **'This date has passed'**
  String get goalPastDateTitle;

  /// Message in the past date warning dialog
  ///
  /// In en, this message translates to:
  /// **'The target date is before today. Save the goal anyway?'**
  String get goalPastDateBody;

  /// Button to save despite the past date
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get goalPastDateSave;

  /// Button to change the target date
  ///
  /// In en, this message translates to:
  /// **'Change date'**
  String get goalPastDateChange;

  /// Title for the mark as done confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Mark this goal as done?'**
  String get goalDoneQuestionTitle;

  /// Message in the mark as done confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Progress is at 100%.'**
  String get goalDoneQuestionBody;

  /// Button to mark a goal as done
  ///
  /// In en, this message translates to:
  /// **'Mark as Done'**
  String get goalMarkDone;

  /// Button to dismiss the mark as done dialog
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get goalNotNow;

  /// Button to add a goal to favorites
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get goalFavoriteAdd;

  /// Button to remove a goal from favorites
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get goalFavoriteRemove;

  /// Section title for goals currently in progress
  ///
  /// In en, this message translates to:
  /// **'Goals in progress'**
  String get goalsInProgressTitle;

  /// Placeholder text for the search field
  ///
  /// In en, this message translates to:
  /// **'Search in this list'**
  String get listSearchHint;

  /// Button to open filter and sort options
  ///
  /// In en, this message translates to:
  /// **'Filter and sort'**
  String get listFilterSort;

  /// Text showing the number of items after filtering and sorting
  ///
  /// In en, this message translates to:
  /// **'Filter and sort ({n})'**
  String listFilterSortCount(int n);

  /// Label for the sort option selector
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get listSortBy;

  /// Chip text showing the current sort option
  ///
  /// In en, this message translates to:
  /// **'Sort by: {sort}'**
  String listSortChip(String sort);

  /// Filter option value: Favorites only
  ///
  /// In en, this message translates to:
  /// **'Favorites only'**
  String get listFavoritesOnly;

  /// Button to clear all filters
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get listClearAll;

  /// Text showing the number of items displayed
  ///
  /// In en, this message translates to:
  /// **'Show {n}'**
  String listShowCount(int n);

  /// Button to remove a specific filter
  ///
  /// In en, this message translates to:
  /// **'Remove filter'**
  String get listRemoveFilter;

  /// Title shown when no items match the filters
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get listNoMatchesTitle;

  /// Message shown when no items match the filters
  ///
  /// In en, this message translates to:
  /// **'Nothing in this list matches those filters. Try fewer filters or a shorter word.'**
  String get listNoMatchesBody;

  /// Title of the Search page and its top bar
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// Home row that opens Search
  ///
  /// In en, this message translates to:
  /// **'Search everything'**
  String get searchEntryRow;

  /// Placeholder of the Search field
  ///
  /// In en, this message translates to:
  /// **'Search titles, tags and notes'**
  String get searchPlaceholder;

  /// Heading of the hint shown before anything is typed in Search
  ///
  /// In en, this message translates to:
  /// **'Search across everything'**
  String get searchHintTitle;

  /// Body of the hint shown before anything is typed in Search
  ///
  /// In en, this message translates to:
  /// **'Find a certificate, note or goal by its title, tag or text.'**
  String get searchHintBody;

  /// Second line of the Search no-matches state
  ///
  /// In en, this message translates to:
  /// **'Try a different word.'**
  String get searchNoMatchesBody;

  /// Accessibility label of the button that clears the Search field
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClear;

  /// Header of a group of Search results: the type name and how many results it has
  ///
  /// In en, this message translates to:
  /// **'{name} · {count}'**
  String searchGroupHeader(String name, int count);

  /// Caption of the Settings group that holds Recently Deleted and Backup
  ///
  /// In en, this message translates to:
  /// **'// your data'**
  String get secData;

  /// Settings row and page title for deleted entries
  ///
  /// In en, this message translates to:
  /// **'Recently Deleted'**
  String get recentlyDeletedTitle;

  /// Help line under the Recently Deleted row in Settings
  ///
  /// In en, this message translates to:
  /// **'Restore items for 30 days.'**
  String get recentlyDeletedRowHelp;

  /// Line under the heading of the Recently Deleted page
  ///
  /// In en, this message translates to:
  /// **'Items stay here for 30 days, then are deleted for good.'**
  String get recentlyDeletedDescription;

  /// Title of the empty Recently Deleted page
  ///
  /// In en, this message translates to:
  /// **'Nothing deleted'**
  String get recentlyDeletedEmptyTitle;

  /// Body of the empty Recently Deleted page
  ///
  /// In en, this message translates to:
  /// **'Items you delete wait here for 30 days before they are gone for good.'**
  String get recentlyDeletedEmptyBody;

  /// Button that brings a deleted entry back
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreAction;

  /// Button that erases a deleted entry for good
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get purgeAction;

  /// Title of the confirmation before erasing a deleted entry
  ///
  /// In en, this message translates to:
  /// **'Delete this for good?'**
  String get purgeTitle;

  /// Body of the confirmation before erasing a deleted entry
  ///
  /// In en, this message translates to:
  /// **'This item will be erased from this device. It cannot be restored.'**
  String get purgeBody;

  /// Days left before a deleted entry is erased for good
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 day left} other{{n} days left}}'**
  String deletedDaysLeft(int n);

  /// Title of the confirmation after Restore
  ///
  /// In en, this message translates to:
  /// **'restored'**
  String get restoredToastTitle;

  /// Body of the confirmation after Restore
  ///
  /// In en, this message translates to:
  /// **'The item is back in your list.'**
  String get restoredToastBody;

  /// Title of the confirmation after Delete permanently
  ///
  /// In en, this message translates to:
  /// **'deleted_for_good'**
  String get purgedToastTitle;

  /// Body of the confirmation after Delete permanently
  ///
  /// In en, this message translates to:
  /// **'The item was erased from this device.'**
  String get purgedToastBody;

  /// Banner when a Restore or Delete permanently fails
  ///
  /// In en, this message translates to:
  /// **'Could not do that. Try again.'**
  String get recentlyDeletedFailed;

  /// Name of one certificate, shown on a Recently Deleted row
  ///
  /// In en, this message translates to:
  /// **'Certificate'**
  String get entryTypeCertificate;

  /// Name of one note, shown on a Recently Deleted row
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get entryTypeNote;

  /// Name of one goal, shown on a Recently Deleted row
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get entryTypeGoal;

  /// Accessibility label of the suggested tags under the Tags field
  ///
  /// In en, this message translates to:
  /// **'Suggested tags'**
  String get tagSuggestionsLabel;

  /// Title of the page that lists every entry with one tag
  ///
  /// In en, this message translates to:
  /// **'#{label}'**
  String tagResultsTitle(String label);

  /// Accessibility label of a tag that opens the tag results
  ///
  /// In en, this message translates to:
  /// **'Show everything tagged {label}'**
  String tagOpenLabel(String label);

  /// Certificates: "Add to favorites"
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get certFavoriteAdd;

  /// Certificates: "Remove from favorites"
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get certFavoriteRemove;

  /// Title of the Favorites section on Home
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favoritesTitle;

  /// Home Favorites section when nothing is starred
  ///
  /// In en, this message translates to:
  /// **'Tap the star on any entry to keep it here.'**
  String get favoritesEmpty;

  /// Sort field: the entry's title
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get sortFieldTitle;

  /// Sort field: when the entry was created
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get sortFieldCreated;

  /// Sort field: when the entry was last changed
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get sortFieldUpdated;

  /// Sort field of certificates: the expiry date
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get sortFieldExpiry;

  /// Sort direction: smallest or oldest first
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get sortAscending;

  /// Sort direction: largest or newest first
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get sortDescending;

  /// Label of the sort direction choice in the filter sheet
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get sortDirectionLabel;

  /// Filter group of certificates: valid, expiring or expired
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get filterGroupStatus;

  /// Filter group of notes: idea, work or personal
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get filterGroupType;

  /// Settings row that opens the Backup page
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get settingsBackupRow;

  /// Help line under the Backup row in Settings
  ///
  /// In en, this message translates to:
  /// **'Export or restore everything in one file.'**
  String get settingsBackupHelp;

  /// Title of the Backup page
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backupTitle;

  /// Introduction on the Backup page
  ///
  /// In en, this message translates to:
  /// **'One encrypted file keeps all your entries and attachments. Keep it somewhere safe.'**
  String get backupIntro;

  /// Button and card title: create a backup file
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get backupExport;

  /// Help line of the Export card
  ///
  /// In en, this message translates to:
  /// **'Create an encrypted file and save or share it.'**
  String get backupExportHelp;

  /// Card title: restore a backup file
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupRestore;

  /// Help line of the Restore card
  ///
  /// In en, this message translates to:
  /// **'Pick a backup file and bring your data back.'**
  String get backupRestoreHelp;

  /// Title of the export page
  ///
  /// In en, this message translates to:
  /// **'Export a backup'**
  String get exportTitle;

  /// Label of the backup password field
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get fieldBackupPassword;

  /// Label of the field that confirms the backup password
  ///
  /// In en, this message translates to:
  /// **'Repeat the password'**
  String get fieldBackupPasswordConfirm;

  /// Warning under the new backup password
  ///
  /// In en, this message translates to:
  /// **'There is no way to recover this password.'**
  String get passwordNoRecovery;

  /// Error: the backup password is too short
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get passwordTooShort;

  /// Error: the two backup passwords differ
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get passwordsDiffer;

  /// Button that creates the backup file
  ///
  /// In en, this message translates to:
  /// **'Create backup'**
  String get exportCreate;

  /// Shown while the backup file is created
  ///
  /// In en, this message translates to:
  /// **'Creating your backup… Please keep the app open.'**
  String get exportCreating;

  /// Export failed
  ///
  /// In en, this message translates to:
  /// **'Could not create the backup. Try again.'**
  String get exportFailed;

  /// Title after the backup was offered to the share sheet
  ///
  /// In en, this message translates to:
  /// **'Your backup is ready'**
  String get exportDoneTitle;

  /// Hint after the share sheet closes
  ///
  /// In en, this message translates to:
  /// **'If you did not save or send the file, export again.'**
  String get exportDoneBody;

  /// Title of the restore page
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get restoreTitle;

  /// Introduction on the restore page
  ///
  /// In en, this message translates to:
  /// **'Choose a backup file made by this app. You will need its password.'**
  String get restoreIntro;

  /// Button that opens the file picker
  ///
  /// In en, this message translates to:
  /// **'Choose a backup file'**
  String get restorePick;

  /// Prompt above the backup password field when restoring
  ///
  /// In en, this message translates to:
  /// **'Enter the password of this backup.'**
  String get restorePasswordPrompt;

  /// Button that opens the chosen backup
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get restoreOpen;

  /// Shown while the backup is decrypted
  ///
  /// In en, this message translates to:
  /// **'Opening the backup…'**
  String get restoreOpening;

  /// Error: wrong password or damaged file
  ///
  /// In en, this message translates to:
  /// **'That password does not open this backup, or the file is damaged.'**
  String get restoreWrongPassword;

  /// Error: the file is not a backup of this app
  ///
  /// In en, this message translates to:
  /// **'This is not a backup file from this app.'**
  String get restoreNotBackup;

  /// Error: the backup comes from a newer app version
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of the app. Update the app to restore it.'**
  String get restoreNewerVersion;

  /// Question above Replace all data and Merge
  ///
  /// In en, this message translates to:
  /// **'How should it be restored?'**
  String get restoreChoose;

  /// Start of the line that says what a backup holds; the attachments line follows
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 entry and} other{{count} entries and}}'**
  String restoreContents(int count);

  /// Restore option: erase the device and use the backup
  ///
  /// In en, this message translates to:
  /// **'Replace all data'**
  String get restoreReplace;

  /// Help of the Replace all data option
  ///
  /// In en, this message translates to:
  /// **'Erases what is on this device and uses the backup.'**
  String get restoreReplaceHelp;

  /// Restore option: keep the device and add the backup
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get restoreMerge;

  /// Help of the Merge option
  ///
  /// In en, this message translates to:
  /// **'Keeps what is on this device and adds the backup\'s entries.'**
  String get restoreMergeHelp;

  /// Title of the confirmation before Replace all data
  ///
  /// In en, this message translates to:
  /// **'Replace all data?'**
  String get replaceTitle;

  /// Body of the confirmation before Replace all data
  ///
  /// In en, this message translates to:
  /// **'Everything on this device is erased and replaced by the backup. This cannot be undone.'**
  String get replaceBody;

  /// Confirm button of Replace all data
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replaceConfirm;

  /// Shown while a backup is restored
  ///
  /// In en, this message translates to:
  /// **'Restoring… Please keep the app open.'**
  String get restoreWorking;

  /// Error: the restore failed and nothing changed
  ///
  /// In en, this message translates to:
  /// **'Restore failed. Your data is unchanged.'**
  String get restoreFailed;

  /// Title of the restore summary
  ///
  /// In en, this message translates to:
  /// **'Restore complete'**
  String get restoreDoneTitle;

  /// Summary: how many entries of one type were restored
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 {type} restored} other{{count} {type} restored}}'**
  String restoreSummaryLine(String type, int count);

  /// Summary: entries skipped by Merge
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 entry was already on this device and not added again} other{{count} entries were already on this device and not added again}}'**
  String restoreSkippedLine(int count);

  /// Summary: attachments restored
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 attachment} other{{count} attachments}}'**
  String restoreAttachmentsLine(int count);

  /// Button that leaves the backup page after a failure
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get restoreClose;

  /// Button that leaves the restore summary
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get restoreDone;

  /// Sort option value: Recently updated
  ///
  /// In en, this message translates to:
  /// **'Recently updated'**
  String get listSortUpdated;

  /// Sort option value: Title A to Z
  ///
  /// In en, this message translates to:
  /// **'Title A to Z'**
  String get listSortTitle;

  /// Section title for the user's skills list
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get skillsTitle;

  /// Subtitle explaining the purpose of the skills section
  ///
  /// In en, this message translates to:
  /// **'What you can do, and how far along you are.'**
  String get skillsTagline;

  /// Button text to add a new skill entry
  ///
  /// In en, this message translates to:
  /// **'Add skill'**
  String get skillsAdd;

  /// Header text for the screen when adding a new skill
  ///
  /// In en, this message translates to:
  /// **'New skill'**
  String get skillsNewTitle;

  /// Header text for the screen when editing an existing skill
  ///
  /// In en, this message translates to:
  /// **'Edit skill'**
  String get skillsEditTitle;

  /// Heading displayed when no skills are available
  ///
  /// In en, this message translates to:
  /// **'No skills yet'**
  String get skillsEmptyTitle;

  /// Instructional text explaining how to add the first skill
  ///
  /// In en, this message translates to:
  /// **'Add a skill to follow your progress.'**
  String get skillsEmptyBody;

  /// Placeholder example text for the name field
  ///
  /// In en, this message translates to:
  /// **'Public speaking'**
  String get skillsHintName;

  /// Placeholder example text for the category field
  ///
  /// In en, this message translates to:
  /// **'Soft skills'**
  String get skillsHintCategory;

  /// Placeholder example text for the notes field
  ///
  /// In en, this message translates to:
  /// **'How you practise, what is next'**
  String get skillsHintNotes;

  /// Label for the input field where the user enters the skill name
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// Label for the dropdown or input field to select a category
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fieldCategory;

  /// Label for the dropdown or input field to select the proficiency level
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get fieldLevel;

  /// Label for the input field to enter years of experience
  ///
  /// In en, this message translates to:
  /// **'Years of experience'**
  String get fieldYearsOfExperience;

  /// Label for the date picker or text field showing last usage
  ///
  /// In en, this message translates to:
  /// **'Last used'**
  String get fieldLastUsed;

  /// Label for the multi-line text area for additional notes
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get fieldNotes;

  /// Error message stating a name is mandatory to save
  ///
  /// In en, this message translates to:
  /// **'Add a name to save this.'**
  String get nameRequired;

  /// Option label representing beginner proficiency level
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get skillLevelBeginner;

  /// Option label representing intermediate proficiency level
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get skillLevelIntermediate;

  /// Option label representing advanced proficiency level
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get skillLevelAdvanced;

  /// Accessibility string announcing the current level name to screen readers
  ///
  /// In en, this message translates to:
  /// **'Level: {level}'**
  String skillLevelSemantics(String level);

  /// Pluralized text displaying the number of years of experience
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{0 years} one{1 year} other{{n} years}}'**
  String skillYears(int n);

  /// Button or link text indicating less than expected experience
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get skillYearsLess;

  /// Button or link text indicating more than expected experience
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get skillYearsMore;

  /// Display text when no category is selected for a skill
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get skillNoCategory;

  /// Placeholder text displayed in an empty value field
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get skillNoValue;

  /// Alert title informing the user of a duplicate skill name
  ///
  /// In en, this message translates to:
  /// **'You already have this skill'**
  String get skillDuplicateTitle;

  /// Alert message asking whether to open existing or save new, using {name}
  ///
  /// In en, this message translates to:
  /// **'A skill named “{name}” already exists. Open it, or save this one anyway?'**
  String skillDuplicateBody(String name);

  /// Button text to open the existing skill with the same name
  ///
  /// In en, this message translates to:
  /// **'Open existing skill'**
  String get skillOpenExisting;

  /// Button text to save the new skill despite the duplicate name
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get skillSaveAnyway;

  /// Button text to initiate linking a certificate to a skill
  ///
  /// In en, this message translates to:
  /// **'Link certificate'**
  String get skillLinkCertificate;

  /// Header title for the sheet listing available certificates
  ///
  /// In en, this message translates to:
  /// **'Link certificates'**
  String get skillLinkSheetTitle;

  /// Confirmation message or button indicating certificates are linked
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get skillLinkDone;

  /// Instruction telling the user to add a certificate before linking
  ///
  /// In en, this message translates to:
  /// **'Add a certificate first, then link it here.'**
  String get skillLinkEmptyBody;

  /// Section header displaying the list of linked certificates
  ///
  /// In en, this message translates to:
  /// **'Linked certificates'**
  String get skillLinkedCertificates;

  /// Button text to remove a specific certificate link
  ///
  /// In en, this message translates to:
  /// **'Remove link'**
  String get skillRemoveLink;

  /// Filter option text for sorting skills alphabetically by name
  ///
  /// In en, this message translates to:
  /// **'Name A to Z'**
  String get skillsSortName;

  /// Message displayed when no skills match the current filters
  ///
  /// In en, this message translates to:
  /// **'Nothing in this list matches those filters. Try fewer filters.'**
  String get skillsNoMatchesBody;

  /// Button text to add a skill to the favorites list
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get skillFavoriteAdd;

  /// Button text to remove a skill from the favorites list
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get skillFavoriteRemove;

  /// Knowledge to learn section title
  ///
  /// In en, this message translates to:
  /// **'To learn'**
  String get learningTitle;

  /// Knowledge to learn section tagline
  ///
  /// In en, this message translates to:
  /// **'Knowledge you want to learn, one topic at a time.'**
  String get learningTagline;

  /// Button to add a new learning topic
  ///
  /// In en, this message translates to:
  /// **'Add topic'**
  String get learningAdd;

  /// Title for the new learning topic form
  ///
  /// In en, this message translates to:
  /// **'New topic'**
  String get learningNewTitle;

  /// Title for the edit learning topic form
  ///
  /// In en, this message translates to:
  /// **'Edit topic'**
  String get learningEditTitle;

  /// Title shown when no learning topics exist
  ///
  /// In en, this message translates to:
  /// **'No topics yet'**
  String get learningEmptyTitle;

  /// Body text shown when no learning topics exist or a stage tab is empty
  ///
  /// In en, this message translates to:
  /// **'Add the first thing you want to learn.'**
  String get learningEmptyBody;

  /// Summary text for an empty learning stage tab
  ///
  /// In en, this message translates to:
  /// **'{stage} · {count}'**
  String learningTabSummary(String stage, int count);

  /// Example title placeholder in the learning topic form
  ///
  /// In en, this message translates to:
  /// **'Dart isolates'**
  String get learningHintTitle;

  /// Example source placeholder in the learning topic form
  ///
  /// In en, this message translates to:
  /// **'Official docs'**
  String get learningHintSource;

  /// Placeholder text for the What to cover field
  ///
  /// In en, this message translates to:
  /// **'What to cover'**
  String get learningHintWhatToCover;

  /// Placeholder text for a resource link URL input
  ///
  /// In en, this message translates to:
  /// **'https://'**
  String get learningHintLink;

  /// Placeholder text for the Learning notes input on topic detail
  ///
  /// In en, this message translates to:
  /// **'Write what you learned'**
  String get learningHintNotes;

  /// Label for the Source field on a learning topic
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get fieldSource;

  /// Label for the What to cover field on a learning topic
  ///
  /// In en, this message translates to:
  /// **'What to cover'**
  String get fieldWhatToCover;

  /// Label for the Resource links section on a learning topic
  ///
  /// In en, this message translates to:
  /// **'Resource links'**
  String get fieldResourceLinks;

  /// Label for the Priority field on a learning topic
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get fieldPriority;

  /// Label for the Review on date field on a learning topic
  ///
  /// In en, this message translates to:
  /// **'Review on'**
  String get fieldReviewOn;

  /// Label for the Stage field on a learning topic
  ///
  /// In en, this message translates to:
  /// **'Stage'**
  String get fieldStage;

  /// Label for the Learning notes section on a learning topic
  ///
  /// In en, this message translates to:
  /// **'Learning notes'**
  String get fieldLearningNotes;

  /// Low priority label for a learning topic
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get learningPriorityLow;

  /// Medium priority label for a learning topic
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get learningPriorityMedium;

  /// High priority label for a learning topic
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get learningPriorityHigh;

  /// Stage label for topics not yet started
  ///
  /// In en, this message translates to:
  /// **'To learn'**
  String get learningStageToLearn;

  /// Stage label for topics currently being studied
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get learningStageLearning;

  /// Stage label for completed learning topics
  ///
  /// In en, this message translates to:
  /// **'Learned'**
  String get learningStageLearned;

  /// Caption showing when a learning topic's stage last changed
  ///
  /// In en, this message translates to:
  /// **'Stage updated {date}'**
  String learningStageUpdated(String date);

  /// Button to save learning notes on topic detail
  ///
  /// In en, this message translates to:
  /// **'Save notes'**
  String get learningSaveNotes;

  /// Button to append another resource link input row
  ///
  /// In en, this message translates to:
  /// **'Add another link'**
  String get learningAddLink;

  /// Tooltip for removing or clearing a resource link row
  ///
  /// In en, this message translates to:
  /// **'Remove link'**
  String get learningRemoveLink;

  /// Number of resource links on a learning topic row
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{0 links} one{1 link} other{{n} links}}'**
  String learningLinkCount(int n);

  /// Metadata text when a learning topic has no review date
  ///
  /// In en, this message translates to:
  /// **'No review date'**
  String get learningNoReviewDate;

  /// Metadata line on a learning topic row combining link count and review date
  ///
  /// In en, this message translates to:
  /// **'{links} · {review}'**
  String learningRowMeta(String links, String review);

  /// Placeholder dash shown when an optional learning topic field is empty
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get learningNoValue;

  /// Default sort option for the learning backlog
  ///
  /// In en, this message translates to:
  /// **'Priority, then review date'**
  String get learningSortDefault;

  /// Sort option ordering learning topics by earliest review date
  ///
  /// In en, this message translates to:
  /// **'Review date'**
  String get learningSortReviewDate;

  /// Message shown when active filters match no learning topics in the current tab
  ///
  /// In en, this message translates to:
  /// **'Nothing in this list matches those filters. Try fewer filters.'**
  String get learningNoMatchesBody;

  /// Tooltip to star a learning topic
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get learningFavoriteAdd;

  /// Tooltip to unstar a learning topic
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get learningFavoriteRemove;

  /// Title of the dialog offering to convert a learned topic into a skill
  ///
  /// In en, this message translates to:
  /// **'Add as a skill?'**
  String get learningAddAsSkillTitle;

  /// Body of the dialog offering to convert a learned topic into a skill
  ///
  /// In en, this message translates to:
  /// **'Turn “{title}” into a skill in your Skills list. You can edit the details before saving.'**
  String learningAddAsSkillBody(String title);

  /// Action button to convert a learned topic into a skill
  ///
  /// In en, this message translates to:
  /// **'Add as skill'**
  String get learningAddAsSkillAction;

  /// Dismiss button for the Add as a skill dialog
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get learningNotNow;

  /// Section label for the skill linked to a learning topic
  ///
  /// In en, this message translates to:
  /// **'Linked skill'**
  String get learningLinkedSkill;

  /// Label of the centre tab that opens the add sheet
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get tabAdd;

  /// Title of the sheet that asks where a new item belongs
  ///
  /// In en, this message translates to:
  /// **'Add something new'**
  String get addSheetTitle;

  /// Line under the title of the add sheet
  ///
  /// In en, this message translates to:
  /// **'Choose where it belongs.'**
  String get addSheetBody;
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
