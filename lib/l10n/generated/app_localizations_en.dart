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
      'There is no account and no recovery. The only way back in is to reset the app. This erases everything on this device, unless you restore a backup afterwards.';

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

  @override
  String get certTitle => 'Certificates';

  @override
  String get certTagline => 'Proof of what you have learned and earned.';

  @override
  String get certAdd => 'Add certificate';

  @override
  String get certNewTitle => 'New certificate';

  @override
  String get certEmptyTitle => 'No certificates yet';

  @override
  String get certEmptyBody => 'Add your first one to keep it safe.';

  @override
  String get fieldTitle => 'Title';

  @override
  String get fieldIssuer => 'Issuer';

  @override
  String get fieldIssueDate => 'Issue date';

  @override
  String get fieldExpiryDate => 'Expiry date';

  @override
  String get fieldCredentialId => 'Credential ID';

  @override
  String get fieldLink => 'Verification link';

  @override
  String get fieldDescription => 'Description';

  @override
  String get fieldTags => 'Tags';

  @override
  String get fieldFile => 'Attach file';

  @override
  String get fieldOptional => 'optional';

  @override
  String get hintTitle => 'Cloud practitioner';

  @override
  String get hintIssuer => 'Example Academy';

  @override
  String get hintDescription => 'What it covers, when to renew';

  @override
  String get datePick => 'Select a date';

  @override
  String get dateClear => 'Clear date';

  @override
  String get tagAdd => 'Add';

  @override
  String get tagHint => 'Add a tag';

  @override
  String get tagHelp => 'Up to 8 tags.';

  @override
  String get tagRemove => 'Remove tag';

  @override
  String get attachFrom => 'Attach a file from';

  @override
  String get attachHelp => 'PDF, JPG or PNG, up to 20 MB.';

  @override
  String get sourceFiles => 'Files';

  @override
  String get sourceGallery => 'Gallery';

  @override
  String get sourceCamera => 'Camera';

  @override
  String get fileReplace => 'Replace';

  @override
  String get fileRemove => 'Remove file';

  @override
  String get fileTooLarge =>
      'This file is larger than 20 MB. Choose a smaller one.';

  @override
  String get fileBadType => 'Only PDF, JPG and PNG files can be attached.';

  @override
  String get fileNone => 'No file attached';

  @override
  String get filePreview => 'File preview';

  @override
  String get fileShare => 'Share file';

  @override
  String get linkOpen => 'Open link';

  @override
  String get save => 'Save';

  @override
  String get titleRequired => 'Add a title to save this.';

  @override
  String get issuerRequired => 'Add an issuer to save this.';

  @override
  String get issueDateRequired => 'Choose an issue date to save this.';

  @override
  String get expiryOrder => 'Expiry date must be after issue date';

  @override
  String get badLink => 'Enter a link that starts with http:// or https://';

  @override
  String get cameraOff =>
      'Camera access is off. Allow it in your phone settings, or attach from Files or Gallery.';

  @override
  String get attachFailed => 'Could not attach this file. Try again.';

  @override
  String get fileUnreadable => 'This file cannot be opened.';

  @override
  String get linkFailed => 'Could not open the link.';

  @override
  String get shareFailed => 'Could not share the file.';

  @override
  String get viewerClose => 'Close';

  @override
  String get savedTitle => 'Saved';

  @override
  String get savedBody => 'Your changes are on this device.';

  @override
  String get storageFullTitle => 'Could not save';

  @override
  String get storageFullBody =>
      'This device is out of storage. Free some space, then try again.';

  @override
  String get discardTitle => 'Discard your changes?';

  @override
  String get discardBody => 'What you typed here has not been saved.';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get discard => 'Discard';

  @override
  String get statusActive => 'Active';

  @override
  String get statusExpiring => 'Expiring soon';

  @override
  String get statusExpired => 'Expired';

  @override
  String get expiryNone => 'No expiry';

  @override
  String get expiryToday => 'Expires today';

  @override
  String get goneTitle => 'This item is gone';

  @override
  String get goneBody => 'It may have been deleted. Go back to the list.';

  @override
  String get backToList => 'Back to list';

  @override
  String expiresInDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Expires in $n days',
      one: 'Expires in 1 day',
    );
    return '$_temp0';
  }

  @override
  String expiredDaysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Expired $n days ago',
      one: 'Expired 1 day ago',
    );
    return '$_temp0';
  }

  @override
  String itemCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items',
      one: '1 item',
      zero: 'No items yet',
    );
    return '$_temp0';
  }

  @override
  String viewerPage(int n, int total) {
    return 'Page $n of $total';
  }

  @override
  String fileSizeKilobytes(String size) {
    return '$size KB';
  }

  @override
  String fileSizeMegabytes(String size) {
    return '$size MB';
  }

  @override
  String get certEditTitle => 'Edit certificate';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get editAction => 'Edit this item';

  @override
  String get deleteAction => 'Delete this item';

  @override
  String get swipeDelete => 'Delete';

  @override
  String get deleteTitle => 'Move to Recently Deleted?';

  @override
  String get deleteConfirm => 'Move to Recently Deleted';

  @override
  String get deleteBody =>
      'You can restore it from Settings, Recently Deleted, for 30 days. After that it is deleted for good.';

  @override
  String get deletedMessage => 'Moved to Recently Deleted';

  @override
  String get undo => 'Undo';

  @override
  String get notesTitle => 'Notes';

  @override
  String get notesTagline => 'Thoughts worth keeping and coming back to.';

  @override
  String get notesAdd => 'Add note';

  @override
  String get notesNewTitle => 'New note';

  @override
  String get notesEditTitle => 'Edit note';

  @override
  String get notesEmptyTitle => 'No notes yet';

  @override
  String get notesEmptyBody => 'Write your first note.';

  @override
  String get notesHintTitle => 'Ideas for the weekend';

  @override
  String get fieldBody => 'Body';

  @override
  String get notesHintBody => 'Write your note';

  @override
  String get notesModeWrite => 'Write';

  @override
  String get notesModePreview => 'Preview';

  @override
  String get fieldType => 'Type';

  @override
  String get noteTypeIdea => 'Idea';

  @override
  String get noteTypeWork => 'Work';

  @override
  String get noteTypePersonal => 'Personal';

  @override
  String get noteContentRequired =>
      'Add a title or write something to save this.';

  @override
  String noteDates(String created, String updated) {
    return 'Created $created · Updated $updated';
  }

  @override
  String get noteFormatHeading => 'Heading';

  @override
  String get noteFormatBold => 'Bold';

  @override
  String get noteFormatItalic => 'Italic';

  @override
  String get noteFormatBulletList => 'Bulleted list';

  @override
  String get noteFormatNumberedList => 'Numbered list';

  @override
  String get noteFormatLink => 'Link';

  @override
  String get noteLinkDialogTitle => 'Add link';

  @override
  String get noteLinkUrlLabel => 'Link URL';

  @override
  String get noteLinkTextLabel => 'Link text';

  @override
  String get noteLinkInsert => 'Insert';

  @override
  String get noteDraftTitle => 'Unsaved draft';

  @override
  String get noteDraftContinue => 'Continue';

  @override
  String get noteFavoriteAdd => 'Add to favorites';

  @override
  String get noteFavoriteRemove => 'Remove from favorites';

  @override
  String notesSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get notesExitSelection => 'Clear selection';

  @override
  String notesDeleteManyTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Move $n notes to Recently Deleted?',
      one: 'Move to Recently Deleted?',
    );
    return '$_temp0';
  }

  @override
  String notesDeletedManyMessage(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Moved $n notes to Recently Deleted',
      one: 'Moved to Recently Deleted',
    );
    return '$_temp0';
  }

  @override
  String get goalsTitle => 'Goals';

  @override
  String get goalsTagline => 'Where you are heading, with a date to aim for.';

  @override
  String get goalsAdd => 'Add goal';

  @override
  String get goalsNewTitle => 'New goal';

  @override
  String get goalsEditTitle => 'Edit goal';

  @override
  String get goalsEmptyTitle => 'No goals yet';

  @override
  String get goalsEmptyBody => 'Write your first goal and give it a date.';

  @override
  String goalsTabSummary(String status, int count) {
    return '$status · $count';
  }

  @override
  String get goalsHintTitle => 'Read 24 books this year';

  @override
  String get fieldWhyItMatters => 'Why it matters';

  @override
  String get goalsHintWhy => 'Why this goal matters to you';

  @override
  String get fieldArea => 'Area';

  @override
  String get goalsHintArea => 'Personal';

  @override
  String get fieldTargetDate => 'Target date';

  @override
  String get fieldStatus => 'Status';

  @override
  String get fieldMilestones => 'Milestones';

  @override
  String get fieldProgress => 'Progress';

  @override
  String get goalStatusInProgress => 'In progress';

  @override
  String get goalStatusPlanned => 'Planned';

  @override
  String get goalStatusDone => 'Done';

  @override
  String get goalStatusAbandoned => 'Abandoned';

  @override
  String get goalOverdue => 'Overdue';

  @override
  String get goalDueToday => 'Due today';

  @override
  String goalDaysLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String goalOverdueBy(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Overdue by $n days',
      one: 'Overdue by 1 day',
    );
    return '$_temp0';
  }

  @override
  String goalTargetDateLine(String date, String due) {
    return '$date · $due';
  }

  @override
  String goalAreaAndDate(String area, String date) {
    return '$area · $date';
  }

  @override
  String get goalNoValue => '—';

  @override
  String goalPercent(int progress) {
    return '$progress%';
  }

  @override
  String get goalProgressHelp => 'Drag to set progress in steps of 5%.';

  @override
  String get goalProgressByMilestones => 'Set by your milestones';

  @override
  String goalMilestonesDone(int done, int total) {
    return '$done / $total done';
  }

  @override
  String goalMilestonesSummary(int done, int total, int progress) {
    return '$done / $total done · Progress $progress%';
  }

  @override
  String get goalReached => 'Goal reached. Nice work.';

  @override
  String get goalSetAside => 'You set this goal aside.';

  @override
  String get goalMilestonesEmpty =>
      'No milestones yet. Add steps to track this goal.';

  @override
  String get goalMilestoneAdd => 'Add milestone';

  @override
  String get goalMilestoneHint => 'Milestone';

  @override
  String get goalMilestoneMoveUp => 'Move up';

  @override
  String get goalMilestoneMoveDown => 'Move down';

  @override
  String get goalMilestoneRemove => 'Remove milestone';

  @override
  String get goalPastDateTitle => 'This date has passed';

  @override
  String get goalPastDateBody =>
      'The target date is before today. Save the goal anyway?';

  @override
  String get goalPastDateSave => 'Save anyway';

  @override
  String get goalPastDateChange => 'Change date';

  @override
  String get goalDoneQuestionTitle => 'Mark this goal as done?';

  @override
  String get goalDoneQuestionBody => 'Progress is at 100%.';

  @override
  String get goalMarkDone => 'Mark as Done';

  @override
  String get goalNotNow => 'Not now';

  @override
  String get goalFavoriteAdd => 'Add to favorites';

  @override
  String get goalFavoriteRemove => 'Remove from favorites';

  @override
  String get goalsInProgressTitle => 'Goals in progress';

  @override
  String get listSearchHint => 'Search in this list';

  @override
  String get listFilterSort => 'Filter and sort';

  @override
  String listFilterSortCount(int n) {
    return 'Filter and sort ($n)';
  }

  @override
  String get listSortBy => 'Sort by';

  @override
  String listSortChip(String sort) {
    return 'Sort by: $sort';
  }

  @override
  String get listFavoritesOnly => 'Favorites only';

  @override
  String get listClearAll => 'Clear all';

  @override
  String listShowCount(int n) {
    return 'Show $n';
  }

  @override
  String get listRemoveFilter => 'Remove filter';

  @override
  String get listNoMatchesTitle => 'No matches';

  @override
  String get listNoMatchesBody =>
      'Nothing in this list matches those filters. Try fewer filters or a shorter word.';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchEntryRow => 'Search everything';

  @override
  String get searchPlaceholder => 'Search titles, tags and notes';

  @override
  String get searchHintTitle => 'Search across everything';

  @override
  String get searchHintBody =>
      'Find a certificate, note or goal by its title, tag or text.';

  @override
  String get searchNoMatchesBody => 'Try a different word.';

  @override
  String get searchClear => 'Clear search';

  @override
  String searchGroupHeader(String name, int count) {
    return '$name · $count';
  }

  @override
  String get secData => '// your data';

  @override
  String get recentlyDeletedTitle => 'Recently Deleted';

  @override
  String get recentlyDeletedRowHelp => 'Restore items for 30 days.';

  @override
  String get recentlyDeletedDescription =>
      'Items stay here for 30 days, then are deleted for good.';

  @override
  String get recentlyDeletedEmptyTitle => 'Nothing deleted';

  @override
  String get recentlyDeletedEmptyBody =>
      'Items you delete wait here for 30 days before they are gone for good.';

  @override
  String get restoreAction => 'Restore';

  @override
  String get purgeAction => 'Delete permanently';

  @override
  String get purgeTitle => 'Delete this for good?';

  @override
  String get purgeBody =>
      'This item will be erased from this device. It cannot be restored.';

  @override
  String deletedDaysLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get restoredToastTitle => 'restored';

  @override
  String get restoredToastBody => 'The item is back in your list.';

  @override
  String get purgedToastTitle => 'deleted_for_good';

  @override
  String get purgedToastBody => 'The item was erased from this device.';

  @override
  String get recentlyDeletedFailed => 'Could not do that. Try again.';

  @override
  String get entryTypeCertificate => 'Certificate';

  @override
  String get entryTypeNote => 'Note';

  @override
  String get entryTypeGoal => 'Goal';

  @override
  String get tagSuggestionsLabel => 'Suggested tags';

  @override
  String tagResultsTitle(String label) {
    return '#$label';
  }

  @override
  String tagOpenLabel(String label) {
    return 'Show everything tagged $label';
  }

  @override
  String get certFavoriteAdd => 'Add to favorites';

  @override
  String get certFavoriteRemove => 'Remove from favorites';

  @override
  String get favoritesTitle => 'Favorites';

  @override
  String get favoritesEmpty => 'Tap the star on any entry to keep it here.';

  @override
  String get sortFieldTitle => 'Title';

  @override
  String get sortFieldCreated => 'Created';

  @override
  String get sortFieldUpdated => 'Updated';

  @override
  String get sortFieldExpiry => 'Expiry date';

  @override
  String get sortAscending => 'Ascending';

  @override
  String get sortDescending => 'Descending';

  @override
  String get sortDirectionLabel => 'Direction';

  @override
  String get filterGroupStatus => 'Status';

  @override
  String get filterGroupType => 'Type';

  @override
  String get settingsBackupRow => 'Backup';

  @override
  String get settingsBackupHelp => 'Export or restore everything in one file.';

  @override
  String get backupTitle => 'Backup';

  @override
  String get backupIntro =>
      'One encrypted file keeps all your entries and attachments. Keep it somewhere safe.';

  @override
  String get backupExport => 'Export';

  @override
  String get backupExportHelp =>
      'Create an encrypted file and save or share it.';

  @override
  String get backupRestore => 'Restore';

  @override
  String get backupRestoreHelp =>
      'Pick a backup file and bring your data back.';

  @override
  String get exportTitle => 'Export a backup';

  @override
  String get fieldBackupPassword => 'Backup password';

  @override
  String get fieldBackupPasswordConfirm => 'Repeat the password';

  @override
  String get passwordNoRecovery => 'There is no way to recover this password.';

  @override
  String get passwordTooShort => 'Use at least 8 characters.';

  @override
  String get passwordsDiffer => 'The passwords do not match.';

  @override
  String get exportCreate => 'Create backup';

  @override
  String get exportCreating =>
      'Creating your backup… Please keep the app open.';

  @override
  String get exportFailed => 'Could not create the backup. Try again.';

  @override
  String get exportDoneTitle => 'Your backup is ready';

  @override
  String get exportDoneBody =>
      'If you did not save or send the file, export again.';

  @override
  String get restoreTitle => 'Restore a backup';

  @override
  String get restoreIntro =>
      'Choose a backup file made by this app. You will need its password.';

  @override
  String get restorePick => 'Choose a backup file';

  @override
  String get restorePasswordPrompt => 'Enter the password of this backup.';

  @override
  String get restoreOpen => 'Open';

  @override
  String get restoreOpening => 'Opening the backup…';

  @override
  String get restoreWrongPassword =>
      'That password does not open this backup, or the file is damaged.';

  @override
  String get restoreNotBackup => 'This is not a backup file from this app.';

  @override
  String get restoreNewerVersion =>
      'This backup was made by a newer version of the app. Update the app to restore it.';

  @override
  String get restoreChoose => 'How should it be restored?';

  @override
  String restoreContents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries and',
      one: '1 entry and',
    );
    return '$_temp0';
  }

  @override
  String get restoreReplace => 'Replace all data';

  @override
  String get restoreReplaceHelp =>
      'Erases what is on this device and uses the backup.';

  @override
  String get restoreMerge => 'Merge';

  @override
  String get restoreMergeHelp =>
      'Keeps what is on this device and adds the backup\'s entries.';

  @override
  String get replaceTitle => 'Replace all data?';

  @override
  String get replaceBody =>
      'Everything on this device is erased and replaced by the backup. This cannot be undone.';

  @override
  String get replaceConfirm => 'Replace';

  @override
  String get restoreWorking => 'Restoring… Please keep the app open.';

  @override
  String get restoreFailed => 'Restore failed. Your data is unchanged.';

  @override
  String get restoreDoneTitle => 'Restore complete';

  @override
  String restoreSummaryLine(String type, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count $type restored',
      one: '1 $type restored',
    );
    return '$_temp0';
  }

  @override
  String restoreSkippedLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries were already on this device and not added again',
      one: '1 entry was already on this device and not added again',
    );
    return '$_temp0';
  }

  @override
  String restoreAttachmentsLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attachments',
      one: '1 attachment',
    );
    return '$_temp0';
  }

  @override
  String get restoreClose => 'Close';

  @override
  String get restoreDone => 'Done';

  @override
  String get listSortUpdated => 'Recently updated';

  @override
  String get listSortTitle => 'Title A to Z';

  @override
  String get skillsTitle => 'Skills';

  @override
  String get skillsTagline => 'What you can do, and how far along you are.';

  @override
  String get skillsAdd => 'Add skill';

  @override
  String get skillsNewTitle => 'New skill';

  @override
  String get skillsEditTitle => 'Edit skill';

  @override
  String get skillsEmptyTitle => 'No skills yet';

  @override
  String get skillsEmptyBody => 'Add a skill to follow your progress.';

  @override
  String get skillsHintName => 'Public speaking';

  @override
  String get skillsHintCategory => 'Soft skills';

  @override
  String get skillsHintNotes => 'How you practise, what is next';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldLevel => 'Level';

  @override
  String get fieldYearsOfExperience => 'Years of experience';

  @override
  String get fieldLastUsed => 'Last used';

  @override
  String get fieldNotes => 'Notes';

  @override
  String get nameRequired => 'Add a name to save this.';

  @override
  String get skillLevelBeginner => 'Beginner';

  @override
  String get skillLevelIntermediate => 'Intermediate';

  @override
  String get skillLevelAdvanced => 'Advanced';

  @override
  String skillLevelSemantics(String level) {
    return 'Level: $level';
  }

  @override
  String skillYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n years',
      one: '1 year',
      zero: '0 years',
    );
    return '$_temp0';
  }

  @override
  String get skillYearsLess => 'Less';

  @override
  String get skillYearsMore => 'More';

  @override
  String get skillNoCategory => 'No category';

  @override
  String get skillNoValue => '—';

  @override
  String get skillDuplicateTitle => 'You already have this skill';

  @override
  String skillDuplicateBody(String name) {
    return 'A skill named “$name” already exists. Open it, or save this one anyway?';
  }

  @override
  String get skillOpenExisting => 'Open existing skill';

  @override
  String get skillSaveAnyway => 'Save anyway';

  @override
  String get skillLinkCertificate => 'Link certificate';

  @override
  String get skillLinkSheetTitle => 'Link certificates';

  @override
  String get skillLinkDone => 'Done';

  @override
  String get skillLinkEmptyBody =>
      'Add a certificate first, then link it here.';

  @override
  String get skillLinkedCertificates => 'Linked certificates';

  @override
  String get skillRemoveLink => 'Remove link';

  @override
  String get skillsSortName => 'Name A to Z';

  @override
  String get skillsNoMatchesBody =>
      'Nothing in this list matches those filters. Try fewer filters.';

  @override
  String get skillFavoriteAdd => 'Add to favorites';

  @override
  String get skillFavoriteRemove => 'Remove from favorites';

  @override
  String get learningTitle => 'To learn';

  @override
  String get learningTagline =>
      'Knowledge you want to learn, one topic at a time.';

  @override
  String get learningAdd => 'Add topic';

  @override
  String get learningNewTitle => 'New topic';

  @override
  String get learningEditTitle => 'Edit topic';

  @override
  String get learningEmptyTitle => 'No topics yet';

  @override
  String get learningEmptyBody => 'Add the first thing you want to learn.';

  @override
  String learningTabSummary(String stage, int count) {
    return '$stage · $count';
  }

  @override
  String get learningHintTitle => 'Dart isolates';

  @override
  String get learningHintSource => 'Official docs';

  @override
  String get learningHintWhatToCover => 'What to cover';

  @override
  String get learningHintLink => 'https://';

  @override
  String get learningHintNotes => 'Write what you learned';

  @override
  String get fieldSource => 'Source';

  @override
  String get fieldWhatToCover => 'What to cover';

  @override
  String get fieldResourceLinks => 'Resource links';

  @override
  String get fieldPriority => 'Priority';

  @override
  String get fieldReviewOn => 'Review on';

  @override
  String get fieldStage => 'Stage';

  @override
  String get fieldLearningNotes => 'Learning notes';

  @override
  String get learningPriorityLow => 'Low';

  @override
  String get learningPriorityMedium => 'Medium';

  @override
  String get learningPriorityHigh => 'High';

  @override
  String get learningStageToLearn => 'To learn';

  @override
  String get learningStageLearning => 'Learning';

  @override
  String get learningStageLearned => 'Learned';

  @override
  String learningStageUpdated(String date) {
    return 'Stage updated $date';
  }

  @override
  String get learningSaveNotes => 'Save notes';

  @override
  String get learningAddLink => 'Add another link';

  @override
  String get learningRemoveLink => 'Remove link';

  @override
  String learningLinkCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n links',
      one: '1 link',
      zero: '0 links',
    );
    return '$_temp0';
  }

  @override
  String get learningNoReviewDate => 'No review date';

  @override
  String learningRowMeta(String links, String review) {
    return '$links · $review';
  }

  @override
  String get learningNoValue => '—';

  @override
  String get learningSortDefault => 'Priority, then review date';

  @override
  String get learningSortReviewDate => 'Review date';

  @override
  String get learningNoMatchesBody =>
      'Nothing in this list matches those filters. Try fewer filters.';

  @override
  String get learningFavoriteAdd => 'Add to favorites';

  @override
  String get learningFavoriteRemove => 'Remove from favorites';

  @override
  String get learningAddAsSkillTitle => 'Add as a skill?';

  @override
  String learningAddAsSkillBody(String title) {
    return 'Turn “$title” into a skill in your Skills list. You can edit the details before saving.';
  }

  @override
  String get learningAddAsSkillAction => 'Add as skill';

  @override
  String get learningNotNow => 'Not now';

  @override
  String get learningLinkedSkill => 'Linked skill';

  @override
  String get tabAdd => 'Add';

  @override
  String get addSheetTitle => 'Add something new';

  @override
  String get addSheetBody => 'Choose where it belongs.';
}
