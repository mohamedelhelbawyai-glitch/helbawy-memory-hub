import '../../../../shared/goal_overview/domain/entities/goal_status.dart';
import 'goal.dart';
import 'goal_milestone_draft.dart';
import 'goal_progress.dart';

/// The editable values of a new or existing goal.
final class GoalDraft {
  const GoalDraft({
    this.title = '',
    this.whyItMatters = '',
    this.area = '',
    this.targetDate,
    this.status = GoalStatus.planned,
    this.progress = 0,
    this.milestones = const [],
    this.tags = const [],
  });

  /// The values of a saved goal, ready to edit.
  factory GoalDraft.of(Goal goal) => GoalDraft(
    title: goal.title,
    whyItMatters: goal.whyItMatters ?? '',
    area: goal.area ?? '',
    targetDate: goal.targetDate,
    status: goal.status,
    progress: goal.progress,
    milestones: List.unmodifiable([
      for (final milestone in goal.milestones)
        GoalMilestoneDraft(
          key: milestone.id,
          title: milestone.title,
          isDone: milestone.isDone,
        ),
    ]),
    tags: List.unmodifiable(goal.tags),
  );

  static const maxTitleLength = 80;
  static const maxTags = 8;

  final String title;
  final String whyItMatters;
  final String area;
  final DateTime? targetDate;
  final GoalStatus status;
  final int progress;
  final List<GoalMilestoneDraft> milestones;
  final List<String> tags;

  static String limitTitle(String title) => title.runes.length <= maxTitleLength
      ? title
      : String.fromCharCodes(title.runes.take(maxTitleLength));

  /// Adds a tag unless it is empty, already there, or one too many.
  GoalDraft withTag(String raw) {
    var tag = raw.trim();
    if (tag.startsWith('#')) tag = tag.substring(1).trim();
    if (tag.isEmpty || tags.contains(tag) || tags.length >= maxTags) {
      return this;
    }
    return copyWith(tags: [...tags, tag]);
  }

  GoalDraft withoutTag(String tag) =>
      copyWith(tags: tags.where((other) => other != tag).toList());

  /// Trims the text and drops milestones without a title before saving.
  GoalDraft resolvedForSave() {
    final kept = [
      for (final milestone in countedMilestones)
        milestone.copyWith(title: milestone.title.trim()),
    ];
    final done = kept.where((milestone) => milestone.isDone).length;
    return copyWith(
      title: limitTitle(title.trim()),
      whyItMatters: whyItMatters.trim(),
      area: area.trim(),
      milestones: kept,
      progress: kept.isEmpty
          ? progress
          : GoalProgress.ofMilestones(done: done, total: kept.length),
    );
  }

  /// Milestones that count towards progress: those with a title.
  List<GoalMilestoneDraft> get countedMilestones => milestones
      .where((milestone) => milestone.title.trim().isNotEmpty)
      .toList();

  bool get hasMilestones => countedMilestones.isNotEmpty;

  /// Reached 100% without being Done.
  bool get asksToMarkDone =>
      progress == GoalProgress.full && status != GoalStatus.done;

  GoalDraft withTargetDate(DateTime? date) => GoalDraft(
    title: title,
    whyItMatters: whyItMatters,
    area: area,
    targetDate: date,
    status: status,
    progress: progress,
    milestones: milestones,
    tags: tags,
  );

  /// Progress set with the slider; milestones decide progress when there are
  /// any.
  GoalDraft withSliderProgress(double value) {
    if (hasMilestones) return this;
    final snapped = GoalProgress.snapToStep(value);
    return copyWith(
      progress: snapped,
      status: GoalProgress.statusAfterRise(status, snapped),
    );
  }

  /// The chosen status wins; choosing Done without milestones completes the
  /// progress.
  GoalDraft withStatus(GoalStatus status) => copyWith(
    status: status,
    progress: status == GoalStatus.done && !hasMilestones
        ? GoalProgress.full
        : progress,
  );

  GoalDraft withMilestoneAdded(int key) =>
      _withMilestones([...milestones, GoalMilestoneDraft(key: key)]);

  GoalDraft withMilestoneTitle(int key, String title) => _withMilestones([
    for (final milestone in milestones)
      milestone.key == key ? milestone.copyWith(title: title) : milestone,
  ]);

  GoalDraft withMilestoneDone(int key, {required bool isDone}) =>
      _withMilestones([
        for (final milestone in milestones)
          milestone.key == key ? milestone.copyWith(isDone: isDone) : milestone,
      ]);

  GoalDraft withMilestoneRemoved(int key) => _withMilestones(
    milestones.where((milestone) => milestone.key != key).toList(),
  );

  /// Moves the milestone at [from] so it ends at index [to].
  GoalDraft withMilestoneMoved({required int from, required int to}) {
    final moved = [...milestones];
    moved.insert(to, moved.removeAt(from));
    return _withMilestones(moved);
  }

  GoalDraft copyWith({
    String? title,
    String? whyItMatters,
    String? area,
    GoalStatus? status,
    int? progress,
    List<GoalMilestoneDraft>? milestones,
    List<String>? tags,
  }) => GoalDraft(
    title: title ?? this.title,
    whyItMatters: whyItMatters ?? this.whyItMatters,
    area: area ?? this.area,
    targetDate: targetDate,
    status: status ?? this.status,
    progress: progress ?? this.progress,
    milestones: milestones ?? this.milestones,
    tags: tags ?? this.tags,
  );

  GoalDraft _withMilestones(List<GoalMilestoneDraft> next) {
    final draft = copyWith(milestones: next);
    final counted = draft.countedMilestones;
    if (counted.isEmpty) return draft;
    final share = GoalProgress.ofMilestones(
      done: counted.where((milestone) => milestone.isDone).length,
      total: counted.length,
    );
    return draft.copyWith(
      progress: share,
      status: GoalProgress.statusAfterRise(status, share),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GoalDraft &&
      other.title == title &&
      other.whyItMatters == whyItMatters &&
      other.area == area &&
      other.targetDate == targetDate &&
      other.status == status &&
      other.progress == progress &&
      other.milestones.length == milestones.length &&
      other.milestones.indexed.every(
        (entry) => milestones[entry.$1] == entry.$2,
      ) &&
      other.tags.length == tags.length &&
      other.tags.indexed.every((entry) => tags[entry.$1] == entry.$2);

  @override
  int get hashCode => Object.hash(
    title,
    whyItMatters,
    area,
    targetDate,
    status,
    progress,
    Object.hashAll(milestones),
    Object.hashAll(tags),
  );
}
