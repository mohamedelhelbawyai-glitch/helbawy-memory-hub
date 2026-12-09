import '../../../../core/result.dart';
import '../../../../shared/link_opener/domain/repositories/link_opener.dart';

final class OpenNoteLink {
  const OpenNoteLink(this._opener);

  final LinkOpener _opener;

  Future<Result<void>> call(Uri link) => _opener.open(link);
}
