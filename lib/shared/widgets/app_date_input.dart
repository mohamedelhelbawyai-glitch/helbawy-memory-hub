import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../utils/assets/app_assets_icons.dart';
import '../utils/date_format.dart';
import 'app_icon.dart';
import 'form_field_label.dart';

/// A calendar date that can be picked and cleared.
class AppDateInput extends StatelessWidget {
  const AppDateInput({
    super.key,
    required this.label,
    required this.value,
    required this.today,
    required this.onChanged,
    this.error,
    this.isOptional = false,
    this.latest,
  });

  static final _first = DateTime(1900);
  static final _last = DateTime(2200, 12, 31);

  final String label;
  final DateTime? value;
  final DateTime today;
  final ValueChanged<DateTime?> onChanged;
  final String? error;
  final bool isOptional;

  /// The last date the picker offers; far in the future when not given.
  final DateTime? latest;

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
    final last = latest ?? _last;
    final wanted = value ?? today;
    final picked = await showDatePicker(
      context: context,
      // A stored date after [last] (a changed clock) opens on [last].
      initialDate: wanted.isAfter(last) ? last : wanted,
      firstDate: _first,
      lastDate: last,
    );
    if (picked != null) onChanged(picked);
  }
}
