import '../entities/note_markdown.dart';

/// Validates an external link entered in the note link dialog.
final class ValidateNoteLink {
  const ValidateNoteLink();

  bool call(String link) => NoteMarkdown.isValidLink(link);
}
