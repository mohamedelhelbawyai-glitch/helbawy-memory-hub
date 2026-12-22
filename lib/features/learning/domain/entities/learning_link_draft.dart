/// A resource link row as edited in the topic form. [key] identifies the row
/// within one form session so removing a row preserves sibling controllers.
final class LearningLinkDraft {
  const LearningLinkDraft({required this.key, this.url = ''});

  final int key;
  final String url;

  LearningLinkDraft copyWith({String? url}) =>
      LearningLinkDraft(key: key, url: url ?? this.url);

  @override
  bool operator ==(Object other) =>
      other is LearningLinkDraft && other.key == key && other.url == url;

  @override
  int get hashCode => Object.hash(key, url);
}
