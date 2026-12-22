import 'learning_link_draft.dart';
import 'learning_priority.dart';
import 'learning_stage.dart';
import 'learning_text.dart';
import 'learning_topic.dart';

/// The editable form values of a new or existing learning topic.
///
/// Learning notes are edited on the detail screen and are intentionally not
/// part of this draft.
final class LearningTopicDraft {
  const LearningTopicDraft({
    this.title = '',
    this.source = '',
    this.whatToCover = '',
    this.links = const [LearningLinkDraft(key: 0)],
    this.priority = LearningPriority.medium,
    this.reviewOn,
    this.stage = LearningStage.toLearn,
    this.tags = const [],
  });

  /// The editable values of a saved topic, ready for the Edit form.
  factory LearningTopicDraft.of(LearningTopic topic) => LearningTopicDraft(
    title: topic.title,
    source: topic.source ?? '',
    whatToCover: topic.whatToCover ?? '',
    links: topic.resourceLinks.isEmpty
        ? const [LearningLinkDraft(key: 0)]
        : List.unmodifiable([
            for (final (index, url) in topic.resourceLinks.indexed)
              LearningLinkDraft(key: index, url: url),
          ]),
    priority: topic.priority,
    reviewOn: topic.reviewOn,
    stage: topic.stage,
    tags: List.unmodifiable(topic.tags),
  );

  static const maxTitleLength = 80;
  static const maxTags = 8;

  final String title;
  final String source;
  final String whatToCover;
  final List<LearningLinkDraft> links;
  final LearningPriority priority;

  /// A calendar date; null when not set.
  final DateTime? reviewOn;
  final LearningStage stage;
  final List<String> tags;

  static String limitTitle(String title) => title.runes.length <= maxTitleLength
      ? title
      : String.fromCharCodes(title.runes.take(maxTitleLength));

  /// Adds a tag unless it is empty, already there in any case, or one too many.
  LearningTopicDraft withTag(String raw) {
    var tag = raw.trim();
    if (tag.startsWith('#')) tag = tag.substring(1).trim();
    final isKnown = tags.any((other) => keyOf(other) == keyOf(tag));
    if (tag.isEmpty || isKnown || tags.length >= maxTags) return this;
    return copyWith(tags: [...tags, tag]);
  }

  LearningTopicDraft withoutTag(String tag) =>
      copyWith(tags: tags.where((other) => other != tag).toList());

  LearningTopicDraft withLinkAdded(int key) => copyWith(
    links: [
      ...links,
      LearningLinkDraft(key: key),
    ],
  );

  LearningTopicDraft withLinkChanged(int key, String url) => copyWith(
    links: [
      for (final link in links)
        link.key == key ? link.copyWith(url: url) : link,
    ],
  );

  /// Removes the row with [key] when more than one row exists, or clears the
  /// sole row to empty using [replacementKey].
  LearningTopicDraft withLinkRemoved(int key, {required int replacementKey}) {
    if (links.length <= 1) {
      return copyWith(links: [LearningLinkDraft(key: replacementKey)]);
    }
    return copyWith(links: links.where((link) => link.key != key).toList());
  }

  LearningTopicDraft withReviewOn(DateTime? date) => LearningTopicDraft(
    title: title,
    source: source,
    whatToCover: whatToCover,
    links: links,
    priority: priority,
    reviewOn: date,
    stage: stage,
    tags: tags,
  );

  /// Non-empty link URLs trimmed in order.
  List<String> get resolvedLinks => [
    for (final link in links)
      if (link.url.trim().isNotEmpty) link.url.trim(),
  ];

  /// Trims text fields and drops blank link rows before saving.
  LearningTopicDraft resolvedForSave() => copyWith(
    title: limitTitle(title.trim()),
    source: source.trim(),
    whatToCover: whatToCover.trim(),
    links: [
      for (final link in links)
        if (link.url.trim().isNotEmpty) link.copyWith(url: link.url.trim()),
    ],
  );

  LearningTopicDraft copyWith({
    String? title,
    String? source,
    String? whatToCover,
    List<LearningLinkDraft>? links,
    LearningPriority? priority,
    LearningStage? stage,
    List<String>? tags,
  }) => LearningTopicDraft(
    title: title ?? this.title,
    source: source ?? this.source,
    whatToCover: whatToCover ?? this.whatToCover,
    links: links ?? this.links,
    priority: priority ?? this.priority,
    reviewOn: reviewOn,
    stage: stage ?? this.stage,
    tags: tags ?? this.tags,
  );

  /// Compares link URLs in order, ignoring local row keys.
  @override
  bool operator ==(Object other) =>
      other is LearningTopicDraft &&
      other.title == title &&
      other.source == source &&
      other.whatToCover == whatToCover &&
      other.priority == priority &&
      other.reviewOn == reviewOn &&
      other.stage == stage &&
      other.links.length == links.length &&
      other.links.indexed.every(
        (entry) => links[entry.$1].url == entry.$2.url,
      ) &&
      other.tags.length == tags.length &&
      other.tags.indexed.every((entry) => tags[entry.$1] == entry.$2);

  @override
  int get hashCode => Object.hash(
    title,
    source,
    whatToCover,
    priority,
    reviewOn,
    stage,
    Object.hashAll(links.map((link) => link.url)),
    Object.hashAll(tags),
  );
}
