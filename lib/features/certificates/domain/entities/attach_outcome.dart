import 'certificate_draft.dart';

enum AttachSource { files, gallery, camera }

/// What came of choosing a file.
sealed class AttachOutcome {
  const AttachOutcome();
}

final class Attached extends AttachOutcome {
  const Attached(this.file);

  final StagedFile file;
}

final class AttachCancelled extends AttachOutcome {
  const AttachCancelled();
}

final class AttachTooLarge extends AttachOutcome {
  const AttachTooLarge();
}

final class AttachBadType extends AttachOutcome {
  const AttachBadType();
}
