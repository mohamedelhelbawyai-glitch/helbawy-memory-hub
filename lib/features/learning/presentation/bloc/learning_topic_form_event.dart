part of 'learning_topic_form_bloc.dart';

enum LearningTextField { title, source, whatToCover }

sealed class LearningTopicFormEvent {
  const LearningTopicFormEvent();
}

/// Opens the form; editing loads the topic first.
final class LearningTopicFormStartedEvent extends LearningTopicFormEvent {
  const LearningTopicFormStartedEvent();
}

final class LearningTopicFormTextChangedEvent extends LearningTopicFormEvent {
  const LearningTopicFormTextChangedEvent(this.field, this.value);

  final LearningTextField field;
  final String value;
}

final class LearningTopicFormPriorityChangedEvent
    extends LearningTopicFormEvent {
  const LearningTopicFormPriorityChangedEvent(this.priority);

  final LearningPriority priority;
}

final class LearningTopicFormReviewOnChangedEvent
    extends LearningTopicFormEvent {
  const LearningTopicFormReviewOnChangedEvent(this.date);

  final DateTime? date;
}

/// Edit form only.
final class LearningTopicFormStageChangedEvent extends LearningTopicFormEvent {
  const LearningTopicFormStageChangedEvent(this.stage);

  final LearningStage stage;
}

final class LearningTopicFormLinkAddedEvent extends LearningTopicFormEvent {
  const LearningTopicFormLinkAddedEvent();
}

final class LearningTopicFormLinkChangedEvent extends LearningTopicFormEvent {
  const LearningTopicFormLinkChangedEvent(this.key, this.url);

  final int key;
  final String url;
}

final class LearningTopicFormLinkRemovedEvent extends LearningTopicFormEvent {
  const LearningTopicFormLinkRemovedEvent(this.key);

  final int key;
}

final class LearningTopicFormTagAddedEvent extends LearningTopicFormEvent {
  const LearningTopicFormTagAddedEvent(this.tag);

  final String tag;
}

final class LearningTopicFormTagRemovedEvent extends LearningTopicFormEvent {
  const LearningTopicFormTagRemovedEvent(this.tag);

  final String tag;
}

final class LearningTopicFormSaveRequestedEvent extends LearningTopicFormEvent {
  const LearningTopicFormSaveRequestedEvent();
}
