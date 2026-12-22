import '../../../../shared/certificate_lookup/domain/entities/certificate_reference.dart';
import 'skill.dart';

/// A skill with the certificates linked to it that are not deleted.
final class SkillDetail {
  const SkillDetail(this.skill, this.linkedCertificates);

  final Skill skill;

  /// In no promised order; presentation sorts them by title.
  final List<CertificateReference> linkedCertificates;

  @override
  bool operator ==(Object other) =>
      other is SkillDetail &&
      other.skill == skill &&
      other.linkedCertificates.length == linkedCertificates.length &&
      other.linkedCertificates.indexed.every(
        (entry) => linkedCertificates[entry.$1] == entry.$2,
      );

  @override
  int get hashCode => Object.hash(skill, Object.hashAll(linkedCertificates));
}
