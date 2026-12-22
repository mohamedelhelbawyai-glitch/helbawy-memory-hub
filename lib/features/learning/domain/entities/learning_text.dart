/// The identity of a tag or title: two texts with the same key are the same
/// for case-insensitive tag deduplication and tag filter matching.
String keyOf(String text) => text.trim().toLowerCase();
