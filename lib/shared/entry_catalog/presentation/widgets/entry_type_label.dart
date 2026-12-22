import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/entry_type.dart';

/// The plural name of a type, as used for group headers.
String entryTypeLabel(AppLocalizations l10n, EntryType type) => switch (type) {
  EntryType.certificate => l10n.certTitle,
  EntryType.note => l10n.notesTitle,
  EntryType.goal => l10n.goalsTitle,
};

/// The singular name of a type, as used on a single row.
String entryTypeName(AppLocalizations l10n, EntryType type) => switch (type) {
  EntryType.certificate => l10n.entryTypeCertificate,
  EntryType.note => l10n.entryTypeNote,
  EntryType.goal => l10n.entryTypeGoal,
};
