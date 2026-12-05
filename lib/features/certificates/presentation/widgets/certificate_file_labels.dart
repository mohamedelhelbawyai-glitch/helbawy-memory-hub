import '../../../../l10n/generated/app_localizations.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../domain/entities/certificate_file.dart';

extension CertificateFileLabels on CertificateFile {
  static const _kilobyte = 1024;
  static const _megabyte = _kilobyte * _kilobyte;

  String get typeLabel => kind.name.toUpperCase();

  String get iconPath => kind == CertificateFileKind.pdf
      ? AppAssetsIcons.fileText
      : AppAssetsIcons.fileImage;

  /// Type and size, such as `PDF · 1.2 MB`.
  String summary(AppLocalizations l10n) {
    final size = sizeBytes >= _megabyte
        ? l10n.fileSizeMegabytes((sizeBytes / _megabyte).toStringAsFixed(1))
        : l10n.fileSizeKilobytes('${(sizeBytes / _kilobyte).ceil()}');
    return '$typeLabel · $size';
  }
}
