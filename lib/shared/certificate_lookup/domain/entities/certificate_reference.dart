/// What another area needs to show or pick a certificate: never its file,
/// dates or tags.
final class CertificateReference {
  const CertificateReference({
    required this.id,
    required this.title,
    required this.issuer,
  });

  final int id;
  final String title;
  final String issuer;

  @override
  bool operator ==(Object other) =>
      other is CertificateReference &&
      other.id == id &&
      other.title == title &&
      other.issuer == issuer;

  @override
  int get hashCode => Object.hash(id, title, issuer);
}
