/// The identity of a name, category or tag: two texts with the same key are
/// the same for grouping, duplicate checks and tag matching.
String keyOf(String text) => text.trim().toLowerCase();
