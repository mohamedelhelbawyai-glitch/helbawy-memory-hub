import '../../../../core/result.dart';
import '../../../../shared/link_opener/domain/repositories/link_opener.dart';

/// Opens a certificate's verification page.
final class OpenVerificationLink {
  const OpenVerificationLink(this._opener);

  final LinkOpener _opener;

  Future<Result<void>> call(String link) => _opener.open(Uri.parse(link));
}
