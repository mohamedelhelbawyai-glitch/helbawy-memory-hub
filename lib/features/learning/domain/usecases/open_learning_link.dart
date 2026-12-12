import '../../../../core/result.dart';
import '../../../../shared/link_opener/domain/repositories/link_opener.dart';

/// Opens a learning topic's resource link in the device browser.
final class OpenLearningLink {
  const OpenLearningLink(this._opener);

  final LinkOpener _opener;

  Future<Result<void>> call(String link) => _opener.open(Uri.parse(link));
}
