import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/utils/date_format.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/form_field_label.dart';
import '../../../../utils/assets/app_assets_icons.dart';

/// A calendar date that can be picked and cleared.
class CertificateDateInput extends StatelessWidget {
  const CertificateDateInput({
    super.key,
    required this.label,
    required this.value,
    required this.today,
    required this.onChanged,
    this.error,
    this.isOptional = false,
  });

  static final _first = DateTime(1900);
  static final _last = DateTime(2200, 12, 31);

  final String label;
  final DateTime? value;
  final DateTime today;
  final ValueChanged<DateTime?> onChanged;
  final String? error;
  final bool isOptional;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final value = this.value;
    return FormFieldLabel(
      label: label,
      isOptional: isOptional,
      child: InkWell(
        onTap: () => _pick(context),
        child: InputDecorator(
          isEmpty: false,
          decoration: InputDecoration(
            errorText: error,
            errorMaxLines: 3,
            prefixIcon: const Center(
              widthFactor: 1,
              heightFactor: 1,
              child: AppIcon(AppAssetsIcons.calendar),
            ),
            suffixIcon: value == null
                ? null
                : IconButton(
                    tooltip: l10n.dateClear,
                    onPressed: () => onChanged(null),
                    icon: const AppIcon(AppAssetsIcons.x),
                  ),
          ),
          child: Text(
            value == null ? l10n.datePick : formatShortDate(context, value),
          ),
        ),
      ),
    );
  }

  Future<void> _pick(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? today,
      firstDate: _first,
      lastDate: _last,
    );
    if (picked != null) onChanged(picked);
  }
}
