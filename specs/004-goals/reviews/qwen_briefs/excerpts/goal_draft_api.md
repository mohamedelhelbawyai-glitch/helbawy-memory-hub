// package:my_hub/features/goals/domain/entities/goal_draft.dart  (to be written after the test)
final class GoalDraft {
  const GoalDraft({String title = '', String whyItMatters = '', String area = '', DateTime? targetDate,
    GoalStatus status = GoalStatus.planned, int progress = 0,
    List<GoalMilestoneDraft> milestones = const [], List<String> tags = const []});
  factory GoalDraft.of(Goal goal);   // copies every field; null whyItMatters/area become ''; milestone key = milestone id
  static const maxTitleLength = 80;
  static const maxTags = 8;
  static String limitTitle(String title);           // first 80 runes (emoji-safe)
  GoalDraft withTag(String raw);                     // trim, drop one leading '#', ignore empty, exact duplicate, or a 9th tag
  GoalDraft withoutTag(String tag);
  GoalDraft withTargetDate(DateTime? date);         // sets or clears the date
  GoalDraft withSliderProgress(double value);       // only when there are no counted milestones (else unchanged): progress = nearest 5, Planned -> In progress when > 0
  GoalDraft withStatus(GoalStatus status);          // sets status; Done with no counted milestones sets progress 100; with milestones progress stays
  GoalDraft withMilestoneAdded(int key);            // appends an empty milestone with that key
  GoalDraft withMilestoneTitle(int key, String title);
  GoalDraft withMilestoneDone(int key, {required bool isDone});
  GoalDraft withMilestoneRemoved(int key);
  GoalDraft withMilestoneMoved({required int from, required int to}); // remove at from, insert at final index to
  // after any milestone change, when countedMilestones is not empty: progress = nearest whole percent of done/counted (halves up), Planned -> In progress when > 0.
  // when no counted milestone is left, progress keeps its last value.
  List<GoalMilestoneDraft> get countedMilestones;   // milestones whose title.trim() is not empty
  bool get hasMilestones;                           // countedMilestones.isNotEmpty
  bool get asksToMarkDone;                          // progress == 100 && status != done
  GoalDraft resolvedForSave();                      // trims title (max 80), whyItMatters, area; drops empty-title milestones, trims the rest
  // fields: title, whyItMatters, area, targetDate, status, progress, milestones, tags; value equality over all of them
}
// package:my_hub/features/goals/domain/entities/goal_milestone_draft.dart
final class GoalMilestoneDraft { const GoalMilestoneDraft({required int key, String title = '', bool isDone = false}); // value equality }
// Goal / GoalMilestone / GoalStatus: see goal_test.dart (aGoal helper) — Goal(id:, title:, whyItMatters:, area:, targetDate:, status:, progress:, completedAt:, isFavorite:, milestones:, tags:, createdAt:, updatedAt:)
