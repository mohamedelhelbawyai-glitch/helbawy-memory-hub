import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/list_query/domain/entities/list_sort.dart';
import '../../../../shared/list_query/presentation/widgets/filter_sort_config.dart';
import '../../../../shared/list_query/presentation/widgets/sort_field_label.dart';
import '../../domain/entities/certificate_status.dart';

/// What "Filter and sort" offers on the Certificates list: every sort field,
/// the expiry date as the certificate's own date, and its status.
FilterSortConfig certificateFilterSortConfig(AppLocalizations l10n) =>
    FilterSortConfig(
      sortFields: SortField.values,
      fieldLabel: (field) =>
          sortFieldLabel(l10n, field, dateLabel: l10n.sortFieldExpiry),
      ownLabel: l10n.filterGroupStatus,
      ownOptions: [
        FilterOption(CertificateStatus.active.name, l10n.statusActive),
        FilterOption(CertificateStatus.expiringSoon.name, l10n.statusExpiring),
        FilterOption(CertificateStatus.expired.name, l10n.statusExpired),
      ],
    );
