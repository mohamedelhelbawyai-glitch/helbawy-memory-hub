part of 'skill_form_bloc.dart';

enum SkillTextField { name, category, notes }

sealed class SkillFormEvent {
  const SkillFormEvent();
}

/// Opens the form; editing loads the skill first.
final class SkillFormStartedEvent extends SkillFormEvent {
  const SkillFormStartedEvent();
}

final class SkillFormTextChangedEvent extends SkillFormEvent {
  const SkillFormTextChangedEvent(this.field, this.value);

  final SkillTextField field;
  final String value;
}

final class SkillFormLevelChangedEvent extends SkillFormEvent {
  const SkillFormLevelChangedEvent(this.level);

  final SkillLevel level;
}

final class SkillFormYearsIncreasedEvent extends SkillFormEvent {
  const SkillFormYearsIncreasedEvent();
}

final class SkillFormYearsDecreasedEvent extends SkillFormEvent {
  const SkillFormYearsDecreasedEvent();
}

final class SkillFormLastUsedChangedEvent extends SkillFormEvent {
  const SkillFormLastUsedChangedEvent(this.date);

  final DateTime? date;
}

final class SkillFormTagAddedEvent extends SkillFormEvent {
  const SkillFormTagAddedEvent(this.tag);

  final String tag;
}

final class SkillFormTagRemovedEvent extends SkillFormEvent {
  const SkillFormTagRemovedEvent(this.tag);

  final String tag;
}

/// The certificates ticked in the picker, replacing the current links.
final class SkillFormCertificatesLinkedEvent extends SkillFormEvent {
  const SkillFormCertificatesLinkedEvent(this.certificates);

  final List<CertificateReference> certificates;
}

final class SkillFormCertificateUnlinkedEvent extends SkillFormEvent {
  const SkillFormCertificateUnlinkedEvent(this.certificateId);

  final int certificateId;
}

final class SkillFormSaveRequestedEvent extends SkillFormEvent {
  const SkillFormSaveRequestedEvent();
}

/// "Save anyway": saves without checking for a duplicate name.
final class SkillFormSaveConfirmedEvent extends SkillFormEvent {
  const SkillFormSaveConfirmedEvent();
}
