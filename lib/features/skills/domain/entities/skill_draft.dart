import '../../../../shared/certificate_lookup/domain/entities/certificate_reference.dart';
import 'skill_detail.dart';
import 'skill_level.dart';
import 'skill_text.dart';

/// The editable values of a new or existing skill.
final class SkillDraft {
  const SkillDraft({
    this.name = '',
    this.category = '',
    this.level = SkillLevel.beginner,
    this.yearsOfExperience = 0,
    this.lastUsed,
    this.notes = '',
    this.tags = const [],
    this.linkedCertificates = const [],
  });

  /// The values of a saved skill with its visible links, ready to edit.
  factory SkillDraft.of(SkillDetail detail) {
    final skill = detail.skill;
    return SkillDraft(
      name: skill.name,
      category: skill.category ?? '',
      level: skill.level,
      yearsOfExperience: skill.yearsOfExperience,
      lastUsed: skill.lastUsed,
      notes: skill.notes ?? '',
      tags: List.unmodifiable(skill.tags),
      linkedCertificates: List.unmodifiable(detail.linkedCertificates),
    );
  }

  static const maxNameLength = 80;
  static const maxTags = 8;
  static const maxYears = 60;

  final String name;
  final String category;
  final SkillLevel level;
  final int yearsOfExperience;

  /// A calendar date; null when not set.
  final DateTime? lastUsed;
  final String notes;
  final List<String> tags;
  final List<CertificateReference> linkedCertificates;

  static String limitName(String name) => name.runes.length <= maxNameLength
      ? name
      : String.fromCharCodes(name.runes.take(maxNameLength));

  /// Adds a tag unless it is empty, already there in any case, or one too many.
  SkillDraft withTag(String raw) {
    var tag = raw.trim();
    if (tag.startsWith('#')) tag = tag.substring(1).trim();
    final isKnown = tags.any((other) => keyOf(other) == keyOf(tag));
    if (tag.isEmpty || isKnown || tags.length >= maxTags) return this;
    return copyWith(tags: [...tags, tag]);
  }

  SkillDraft withoutTag(String tag) =>
      copyWith(tags: tags.where((other) => other != tag).toList());

  bool get canIncreaseYears => yearsOfExperience < maxYears;

  bool get canDecreaseYears => yearsOfExperience > 0;

  SkillDraft withYearsIncreased() =>
      copyWith(yearsOfExperience: (yearsOfExperience + 1).clamp(0, maxYears));

  SkillDraft withYearsDecreased() =>
      copyWith(yearsOfExperience: (yearsOfExperience - 1).clamp(0, maxYears));

  SkillDraft withLastUsed(DateTime? date) => SkillDraft(
    name: name,
    category: category,
    level: level,
    yearsOfExperience: yearsOfExperience,
    lastUsed: date,
    notes: notes,
    tags: tags,
    linkedCertificates: linkedCertificates,
  );

  /// Replaces the links, keeping the first entry for each certificate.
  SkillDraft withLinkedCertificates(List<CertificateReference> certificates) {
    final seen = <int>{};
    return copyWith(
      linkedCertificates: [
        for (final certificate in certificates)
          if (seen.add(certificate.id)) certificate,
      ],
    );
  }

  SkillDraft withoutLinkedCertificate(int certificateId) => copyWith(
    linkedCertificates: linkedCertificates
        .where((certificate) => certificate.id != certificateId)
        .toList(),
  );

  Set<int> get linkedCertificateIds => {
    for (final certificate in linkedCertificates) certificate.id,
  };

  /// The links the owner removed since [opening]. Links hidden because their
  /// certificate is deleted were never in [opening], so they are kept.
  Set<int> unlinkedSince(SkillDraft opening) =>
      opening.linkedCertificateIds.difference(linkedCertificateIds);

  bool nameChangedSince(SkillDraft opening) =>
      name.trim() != opening.name.trim();

  SkillDraft resolvedForSave() => copyWith(
    name: limitName(name.trim()),
    category: category.trim(),
    notes: notes.trim(),
  );

  SkillDraft copyWith({
    String? name,
    String? category,
    SkillLevel? level,
    int? yearsOfExperience,
    String? notes,
    List<String>? tags,
    List<CertificateReference>? linkedCertificates,
  }) => SkillDraft(
    name: name ?? this.name,
    category: category ?? this.category,
    level: level ?? this.level,
    yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
    lastUsed: lastUsed,
    notes: notes ?? this.notes,
    tags: tags ?? this.tags,
    linkedCertificates: linkedCertificates ?? this.linkedCertificates,
  );

  /// Links compare as a set of certificate ids, in any order.
  @override
  bool operator ==(Object other) {
    if (other is! SkillDraft) return false;
    final otherIds = other.linkedCertificateIds;
    final ids = linkedCertificateIds;
    return other.name == name &&
        other.category == category &&
        other.level == level &&
        other.yearsOfExperience == yearsOfExperience &&
        other.lastUsed == lastUsed &&
        other.notes == notes &&
        other.tags.length == tags.length &&
        other.tags.indexed.every((entry) => tags[entry.$1] == entry.$2) &&
        otherIds.length == ids.length &&
        otherIds.containsAll(ids);
  }

  @override
  int get hashCode => Object.hash(
    name,
    category,
    level,
    yearsOfExperience,
    lastUsed,
    notes,
    Object.hashAll(tags),
    Object.hashAllUnordered(linkedCertificateIds),
  );
}
