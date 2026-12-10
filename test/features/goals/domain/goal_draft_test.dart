import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/goals/domain/entities/goal.dart';
import 'package:my_hub/features/goals/domain/entities/goal_draft.dart';
import 'package:my_hub/features/goals/domain/entities/goal_milestone.dart';
import 'package:my_hub/features/goals/domain/entities/goal_milestone_draft.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';

GoalDraft withMilestones(List<(String, bool)> items) {
  var draft = const GoalDraft();
  for (final (index, (title, isDone)) in items.indexed) {
    draft = draft
        .withMilestoneAdded(index + 1)
        .withMilestoneTitle(index + 1, title)
        .withMilestoneDone(index + 1, isDone: isDone);
  }
  return draft;
}

void main() {
  test('limitTitle keeps 80 runes in English, Arabic and emoji', () {
    expect(GoalDraft.limitTitle('a' * 81), 'a' * 80);
    expect(GoalDraft.limitTitle('ب' * 81).runes.length, 80);
    expect(GoalDraft.limitTitle('${'a' * 79}😀!'), '${'a' * 79}😀');
  });

  test(
    'tags trim, drop one leading #, ignore empty, duplicate and a ninth',
    () {
      var draft = const GoalDraft()
          .withTag('  #books ')
          .withTag(' ')
          .withTag('#')
          .withTag('books');
      expect(draft.tags, ['books']);
      for (var i = 0; i < 10; i++) {
        draft = draft.withTag('t$i');
      }
      expect(draft.tags.length, 8);
      expect(draft.withoutTag('books').tags.contains('books'), isFalse);
    },
  );

  test('of copies every field with milestone key = id', () {
    final goal = Goal(
      id: 3,
      title: 'Run',
      whyItMatters: null,
      area: 'Health',
      targetDate: DateTime(2027, 1, 1),
      status: GoalStatus.inProgress,
      progress: 50,
      completedAt: null,
      isFavorite: false,
      milestones: const [
        GoalMilestone(id: 11, title: 'Week 1', isDone: true),
        GoalMilestone(id: 12, title: 'Week 2', isDone: false),
      ],
      tags: const ['fit'],
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 2),
    );
    expect(
      GoalDraft.of(goal),
      GoalDraft(
        title: 'Run',
        area: 'Health',
        targetDate: DateTime(2027, 1, 1),
        status: GoalStatus.inProgress,
        progress: 50,
        milestones: const [
          GoalMilestoneDraft(key: 11, title: 'Week 1', isDone: true),
          GoalMilestoneDraft(key: 12, title: 'Week 2'),
        ],
        tags: const ['fit'],
      ),
    );
  });

  test('withTargetDate sets and clears the date', () {
    final dated = const GoalDraft().withTargetDate(DateTime(2027, 1, 1));
    expect(dated.targetDate, DateTime(2027, 1, 1));
    expect(dated.withTargetDate(null).targetDate, isNull);
  });

  test('slider snaps to 5 and raises Planned without milestones', () {
    final draft = const GoalDraft().withSliderProgress(42.6);
    expect(draft.progress, 45);
    expect(draft.status, GoalStatus.inProgress);
  });

  test('slider does nothing with counted milestones', () {
    final draft = withMilestones([('One', false)]);
    expect(draft.withSliderProgress(80), draft);
  });

  test('choosing Done without milestones sets 100%', () {
    expect(const GoalDraft().withStatus(GoalStatus.done).progress, 100);
  });

  test('choosing Done with milestones keeps the milestone share', () {
    final draft = withMilestones([
      ('One', true),
      ('Two', false),
      ('Three', false),
    ]).withStatus(GoalStatus.done);
    expect(draft.progress, 33);
    expect(draft.status, GoalStatus.done);
  });

  test('a status chosen after the slider wins', () {
    final draft = const GoalDraft()
        .withSliderProgress(30)
        .withStatus(GoalStatus.planned);
    expect(draft.status, GoalStatus.planned);
    expect(draft.progress, 30);
  });

  test('ticking a milestone recomputes progress and raises Planned', () {
    final draft = withMilestones([
      ('One', true),
      ('Two', false),
      ('Three', false),
    ]);
    expect(draft.progress, 33);
    expect(draft.status, GoalStatus.inProgress);
  });

  test('empty-title milestones are not counted', () {
    final draft = withMilestones([('One', true), ('  ', false)]);
    expect(draft.countedMilestones.length, 1);
    expect(draft.progress, 100);
    expect(draft.hasMilestones, isTrue);
  });

  test('removing the last counted milestone keeps progress', () {
    final draft = withMilestones([('One', true)]).withMilestoneRemoved(1);
    expect(draft.progress, 100);
    expect(draft.hasMilestones, isFalse);
    expect(draft.milestones.isEmpty, isTrue);
  });

  test('removing a milestone recomputes progress', () {
    final draft = withMilestones([('One', true), ('Two', false)])
        .withMilestoneRemoved(2);
    expect(draft.progress, 100);
  });

  test('move uses the final index', () {
    final draft = withMilestones([('A', false), ('B', false), ('C', false)]);
    expect(
      draft.withMilestoneMoved(from: 0, to: 2).milestones.map((m) => m.title),
      ['B', 'C', 'A'],
    );
    expect(
      draft.withMilestoneMoved(from: 2, to: 0).milestones.map((m) => m.title),
      ['C', 'A', 'B'],
    );
    expect(
      draft.withMilestoneMoved(from: 1, to: 0).milestones.map((m) => m.title),
      ['B', 'A', 'C'],
    );
  });

  test('resolvedForSave trims text and drops empty milestones', () {
    final draft = GoalDraft(
      title: '  Run  ',
      whyItMatters: ' why ',
      area: ' Health ',
      milestones: const [
        GoalMilestoneDraft(key: 1, title: ' Week 1 ', isDone: true),
        GoalMilestoneDraft(key: 2, title: '   '),
      ],
    ).resolvedForSave();
    expect(draft.title, 'Run');
    expect(draft.whyItMatters, 'why');
    expect(draft.area, 'Health');
    expect(
      draft.milestones,
      equals(const [GoalMilestoneDraft(key: 1, title: 'Week 1', isDone: true)]),
    );
    expect(draft.progress, 100);
  });

  test('asksToMarkDone only at 100% when not Done', () {
    expect(const GoalDraft(progress: 100).asksToMarkDone, isTrue);
    expect(
      const GoalDraft(progress: 100, status: GoalStatus.done).asksToMarkDone,
      isFalse,
    );
    expect(const GoalDraft(progress: 95).asksToMarkDone, isFalse);
  });

  test('value equality supports the dirty check', () {
    expect(
      const GoalDraft(title: 'A', tags: ['x']),
      const GoalDraft(title: 'A', tags: ['x']),
    );
    expect(
      const GoalDraft(title: 'A').hashCode,
      const GoalDraft(title: 'A').hashCode,
    );
    expect(const GoalDraft(title: 'A') == const GoalDraft(title: 'B'), isFalse);
  });
}
