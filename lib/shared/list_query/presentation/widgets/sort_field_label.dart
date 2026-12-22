import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/list_sort.dart';

/// The name of a sort field; [dateLabel] names the type's own date.
String sortFieldLabel(
  AppLocalizations l10n,
  SortField field, {
  required String dateLabel,
}) => switch (field) {
  SortField.title => l10n.sortFieldTitle,
  SortField.created => l10n.sortFieldCreated,
  SortField.updated => l10n.sortFieldUpdated,
  SortField.date => dateLabel,
};
