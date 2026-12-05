import '../repositories/preview_privacy.dart';

final class SetPreviewPrivacy {
  const SetPreviewPrivacy(this._privacy);

  final PreviewPrivacy _privacy;

  Future<void> call({required bool isHidden}) => _privacy.setHidden(isHidden);
}
