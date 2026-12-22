import '../entities/learning_topic_draft.dart';

/// Everything that stops a learning topic draft from being saved.
final class LearningValidation {
  const LearningValidation({
    this.titleRequired = false,
    this.invalidLinkKeys = const {},
  });

  final bool titleRequired;
  final Set<int> invalidLinkKeys;

  bool get isValid => !titleRequired && invalidLinkKeys.isEmpty;

  @override
  bool operator ==(Object other) =>
      other is LearningValidation &&
      other.titleRequired == titleRequired &&
      other.invalidLinkKeys.length == invalidLinkKeys.length &&
      other.invalidLinkKeys.containsAll(invalidLinkKeys);

  @override
  int get hashCode =>
      Object.hash(titleRequired, Object.hashAllUnordered(invalidLinkKeys));
}

/// Validates a learning topic draft before saving.
final class ValidateLearningTopic {
  const ValidateLearningTopic();

  static final _whitespace = RegExp(r'\s');
  static final _webScheme = RegExp('https?://', caseSensitive: false);

  /// True when trimmed [raw] is a non-empty `http://` or `https://` URL with
  /// no internal whitespace and a dotted host.
  static bool isValidWebUrl(String raw) {
    final link = raw.trim();
    if (link.isEmpty || link.contains(_whitespace)) return false;
    if (!link.startsWith(_webScheme)) return false;
    return Uri.tryParse(link)?.host.contains('.') == true;
  }

  LearningValidation call(LearningTopicDraft draft) => LearningValidation(
    titleRequired: draft.title.trim().isEmpty,
    invalidLinkKeys: {
      for (final row in draft.links)
        if (row.url.trim().isNotEmpty && !isValidWebUrl(row.url)) row.key,
    },
  );
}
