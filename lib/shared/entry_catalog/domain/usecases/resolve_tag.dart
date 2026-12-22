/// The tag to store for what the owner typed: an existing tag keeps its
/// spelling when the text matches it ignoring case (D15).
final class ResolveTag {
  const ResolveTag();

  String call(List<String> allTags, String typed) {
    final text = typed.trim();
    final lower = text.toLowerCase();
    return allTags.where((tag) => tag.toLowerCase() == lower).firstOrNull ??
        text;
  }
}
