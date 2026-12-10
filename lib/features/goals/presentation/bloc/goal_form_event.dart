part of 'goal_form_bloc.dart';

enum GoalTextField { title, whyItMatters, area }

sealed class GoalFormEvent {
  const GoalFormEvent();
}

/// Opens the form; editing loads the goal first.
final class GoalFormStartedEvent extends GoalFormEvent {
  const GoalFormStartedEvent();
}

final class GoalFormTextChangedEvent extends GoalFormEvent {
  const GoalFormTextChangedEvent(this.field, this.value);

  final GoalTextField field;
  final String value;
}

final class GoalFormTargetDateChangedEvent extends GoalFormEvent {
  const GoalFormTargetDateChangedEvent(this.date);

  final DateTime? date;
}

final class GoalFormMilestoneAddedEvent extends GoalFormEvent {
  const GoalFormMilestoneAddedEvent();
}

final class GoalFormMilestoneTitleChangedEvent extends GoalFormEvent {
  const GoalFormMilestoneTitleChangedEvent(this.key, this.title);

  final int key;
  final String title;
}

final class GoalFormMilestoneDoneChangedEvent extends GoalFormEvent {
  const GoalFormMilestoneDoneChangedEvent(this.key, {required this.isDone});

  final int key;
  final bool isDone;
}

final class GoalFormMilestoneRemovedEvent extends GoalFormEvent {
  const GoalFormMilestoneRemovedEvent(this.key);

  final int key;
}

/// Moves the milestone at [from] so it ends at index [to].
final class GoalFormMilestoneMovedEvent extends GoalFormEvent {
  const GoalFormMilestoneMovedEvent({required this.from, required this.to});

  final int from;
  final int to;
}

final class GoalFormTagAddedEvent extends GoalFormEvent {
  const GoalFormTagAddedEvent(this.tag);

  final String tag;
}

final class GoalFormTagRemovedEvent extends GoalFormEvent {
  const GoalFormTagRemovedEvent(this.tag);

  final String tag;
}

final class GoalFormSaveRequestedEvent extends GoalFormEvent {
  const GoalFormSaveRequestedEvent();
}

/// "Save anyway" after the past-date question.
final class GoalFormSaveConfirmedEvent extends GoalFormEvent {
  const GoalFormSaveConfirmedEvent();
}

/// "Mark as Done" after a save at 100%.
final class GoalFormMarkDoneAcceptedEvent extends GoalFormEvent {
  const GoalFormMarkDoneAcceptedEvent();
}

/// "Not now" or a dismissed Done question.
final class GoalFormMarkDoneDeclinedEvent extends GoalFormEvent {
  const GoalFormMarkDoneDeclinedEvent();
}

/// The status picked with the chips, when editing.
final class GoalFormStatusChangedEvent extends GoalFormEvent {
  const GoalFormStatusChangedEvent(this.status);

  final GoalStatus status;
}

/// The slider value, when editing a goal without milestones.
final class GoalFormProgressChangedEvent extends GoalFormEvent {
  const GoalFormProgressChangedEvent(this.value);

  final double value;
}
