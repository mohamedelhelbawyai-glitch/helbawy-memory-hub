import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import 'pin_key.dart';

/// The numeric keypad. It keeps the 1-2-3 order in both languages.
class PinKeypad extends StatelessWidget {
  const PinKeypad({
    super.key,
    required this.isEnabled,
    required this.onDigit,
    required this.onDelete,
    this.onBiometric,
  });

  final bool isEnabled;
  final ValueChanged<int> onDigit;
  final VoidCallback onDelete;

  /// Null hides the biometric key.
  final VoidCallback? onBiometric;

  static const _rows = [
    [1, 2, 3],
    [4, 5, 6],
    [7, 8, 9],
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onBiometric = this.onBiometric;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppSizes.pinKeypadWidth),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          spacing: AppSpacing.s12,
          children: [
            for (final digits in _rows)
              PinKeyRow(
                children: [
                  for (final digit in digits)
                    PinKey.digit(digit, onPressed: _press(digit)),
                ],
              ),
            PinKeyRow(
              children: [
                onBiometric == null
                    ? const SizedBox.shrink()
                    : PinKey.action(
                        label: l10n.useBio,
                        onPressed: isEnabled ? onBiometric : null,
                        child: const AppIcon(AppAssetsIcons.fingerprint),
                      ),
                PinKey.digit(0, onPressed: _press(0)),
                PinKey.action(
                  label: l10n.delDigit,
                  onPressed: isEnabled ? onDelete : null,
                  child: const AppIcon(AppAssetsIcons.delete),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  VoidCallback? _press(int digit) => isEnabled ? () => onDigit(digit) : null;
}
