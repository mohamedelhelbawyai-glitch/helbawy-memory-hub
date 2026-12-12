import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/learning/domain/entities/learning_stage.dart';
import 'package:my_hub/features/learning/domain/usecases/change_learning_stage.dart';
import 'package:my_hub/features/learning/domain/usecases/get_learning_topic.dart';
import 'package:my_hub/features/learning/domain/usecases/link_skill_to_topic.dart';
import 'package:my_hub/features/learning/domain/usecases/open_learning_link.dart';
import 'package:my_hub/features/learning/domain/usecases/save_learning_notes.dart';
import 'package:my_hub/features/learning/domain/usecases/set_learning_topic_favorite.dart';
import 'package:my_hub/features/learning/domain/usecases/watch_learning_topics.dart';
import 'package:my_hub/features/learning/presentation/bloc/learning_topic_detail_cubit.dart';
import 'package:my_hub/features/skills/domain/entities/skill_level.dart';
import 'package:my_hub/shared/link_opener/domain/repositories/link_opener.dart';
import 'package:my_hub/shared/skill_lookup/domain/entities/skill_reference.dart';

import '../../../support/fakes.dart';
import '../../../support/learning_fakes.dart';
import '../../../support/skill_fakes.dart';

final class _ControllableLinks implements LinkOpener {
  bool fails = false;
  Completer<void>? hold;
  final opened = <Uri>[];

  @override
  Future<Result<void>> open(Uri link) async {
    opened.add(link);
    await hold?.future;
    return fails
        ? const Failed(Failure(FailureKind.actionFailed))
        : const Success(null);
  }
}

void main() {
  late FakeLearningTopicRepository topics;
  late FakeSkillRepository skills;
  late _ControllableLinks links;
  late TestClock clock;
  late LearningTopicDetailCubit cubit;

  LearningTopicDetailCubit build(int id) => LearningTopicDetailCubit(
    id,
    getTopic: GetLearningTopic(topics),
    watchTopics: WatchLearningTopics(topics),
    setFavorite: SetLearningTopicFavorite(topics),
    changeStage: ChangeLearningStage(topics),
    saveNotes: SaveLearningNotes(topics),
    linkSkill: LinkSkillToTopic(topics),
    openLink: OpenLearningLink(links),
    clock: clock.call,
  );

  setUp(() {
    topics = FakeLearningTopicRepository();
    skills = FakeSkillRepository();
    topics.followSkills(skills);
    links = _ControllableLinks();
    clock = TestClock();
    cubit = build(1);
  });

  tearDown(() => cubit.close());

  test('Loading → Loaded, Error → retry → Loaded, and NotFound on missing or deleted reload', () async {
    topics.isUnreadable = true;
    await cubit.load();
    expect(cubit.state, isA<LearningTopicDetailErrorState>());

    topics.isUnreadable = false;
    topics.items.add(aLearningTopic(id: 1, learningNotes: 'Initial'));
    await cubit.load();

    final loaded = cubit.state as LearningTopicDetailLoadedState;
    expect(loaded.detail.topic.id, 1);
    expect(loaded.notesDraft, 'Initial');
    expect(loaded.hasUnsavedNotes, isFalse);

    await topics.delete(1);
    await pumpEventQueue();
    expect(cubit.state, isA<LearningTopicDetailNotFoundState>());
  });

  test('initial read of missing topic emits NotFound', () async {
    await cubit.load();
    expect(cubit.state, isA<LearningTopicDetailNotFoundState>());
  });

  test('reload on skill changes updates linkedSkill and preserves unsaved notesDraft', () async {
    skills.items.add(aSkill(id: 7, name: 'Dart', level: SkillLevel.beginner));
    topics.items.add(
      aLearningTopic(
        id: 1,
        stage: LearningStage.learned,
        linkedSkillId: 7,
        learningNotes: 'Saved',
      ),
    );
    await cubit.load();

    var loaded = cubit.state as LearningTopicDetailLoadedState;
    expect(
      loaded.detail.linkedSkill,
      const SkillReference(
        id: 7,
        name: 'Dart',
        level: SkillReferenceLevel.beginner,
      ),
    );

    // Edit notes unsaved, then soft-delete linked skill → unsaved draft stays intact.
    cubit.updateNotesDraft('Unsaved edit');
    final versionBefore =
        (cubit.state as LearningTopicDetailLoadedState).notesSyncVersion;

    await skills.delete(7);
    await pumpEventQueue();

    loaded = cubit.state as LearningTopicDetailLoadedState;
    expect(loaded.detail.linkedSkill, isNull);
    expect(loaded.notesDraft, 'Unsaved edit');
    expect(loaded.notesSyncVersion, versionBefore);

    // Discard notes, then restore linked skill → linkedSkill returns.
    cubit.discardNotesDraft();
    await skills.restore(7);
    await pumpEventQueue();

    loaded = cubit.state as LearningTopicDetailLoadedState;
    expect(loaded.detail.linkedSkill?.id, 7);
    expect(loaded.notesDraft, 'Saved');
  });

  test(
    'reload when clean syncs updated saved notes and bumps notesSyncVersion',
    () async {
      topics.items.add(aLearningTopic(id: 1, learningNotes: 'Old'));
      await cubit.load();
      final versionBefore =
          (cubit.state as LearningTopicDetailLoadedState).notesSyncVersion;

      await topics.updateLearningNotes(1, 'Updated externally');
      await pumpEventQueue();

      final loaded = cubit.state as LearningTopicDetailLoadedState;
      expect(loaded.notesDraft, 'Updated externally');
      expect(loaded.notesSyncVersion, versionBefore + 1);
    },
  );

  test(
    'toggleFavorite is optimistic, guards repeat calls, and reverts on failure',
    () async {
      topics.items.add(aLearningTopic(id: 1));
      await cubit.load();

      topics.holdFavorite = Completer<void>();
      final pending = cubit.toggleFavorite();
      expect(
        (cubit.state as LearningTopicDetailLoadedState).detail.topic.isFavorite,
        isTrue,
      );
      await cubit.toggleFavorite(); // ignored while in-flight
      topics.holdFavorite!.complete();
      await pending;

      topics.holdFavorite = null;
      topics.favoriteFailure = FailureKind.saveFailed;
      await cubit.toggleFavorite();

      final loaded = cubit.state as LearningTopicDetailLoadedState;
      expect(loaded.detail.topic.isFavorite, isTrue);
      expect(loaded.actionFailureCount, 1);
    },
  );

  group('changeStage', () {
    test('saves immediately, no-ops on same stage, guards in-flight, preserves unsaved notes, and prompts add-as-skill only when unlinked Learned', () async {
      topics.items.add(aLearningTopic(id: 1, stage: LearningStage.toLearn));
      await cubit.load();
      cubit.updateNotesDraft('Typing notes');

      // Same stage is a no-op.
      await cubit.changeStage(LearningStage.toLearn);
      expect(
        (cubit.state as LearningTopicDetailLoadedState)
            .detail
            .topic
            .stageChangedAt,
        isNull,
      );

      // In-flight guard while moving to Learning.
      topics.holdStage = Completer<void>();
      final first = cubit.changeStage(LearningStage.learning);
      expect(
        (cubit.state as LearningTopicDetailLoadedState).isSavingStage,
        isTrue,
      );
      await cubit.changeStage(LearningStage.learned); // ignored while saving
      topics.holdStage!.complete();
      await first;
      await pumpEventQueue();

      var loaded = cubit.state as LearningTopicDetailLoadedState;
      expect(loaded.isSavingStage, isFalse);
      expect(loaded.detail.topic.stage, LearningStage.learning);
      expect(loaded.notesDraft, 'Typing notes');
      expect(loaded.addSkillPromptCount, 0);

      // Moving to Learned while unlinked bumps addSkillPromptCount.
      topics.holdStage = null;
      await cubit.changeStage(LearningStage.learned);
      await pumpEventQueue();

      loaded = cubit.state as LearningTopicDetailLoadedState;
      expect(loaded.detail.topic.stage, LearningStage.learned);
      expect(loaded.addSkillPromptCount, 1);
      expect(loaded.notesDraft, 'Typing notes');

      // Link a skill, move back to Learning, then back to Learned → no re-prompt.
      skills.items.add(aSkill(id: 7));
      await cubit.linkSkill(7);
      await pumpEventQueue();
      await cubit.changeStage(LearningStage.learning);
      await pumpEventQueue();
      await cubit.changeStage(LearningStage.learned);
      await pumpEventQueue();

      loaded = cubit.state as LearningTopicDetailLoadedState;
      expect(loaded.addSkillPromptCount, 1);
    });

    test('reverts stage and stageChangedAt on failure and increments actionFailureCount', () async {
      topics.items.add(aLearningTopic(id: 1, stage: LearningStage.toLearn));
      await cubit.load();
      topics.stageFailure = FailureKind.saveFailed;

      await cubit.changeStage(LearningStage.learned);

      final loaded = cubit.state as LearningTopicDetailLoadedState;
      expect(loaded.detail.topic.stage, LearningStage.toLearn);
      expect(loaded.detail.topic.stageChangedAt, isNull);
      expect(loaded.isSavingStage, isFalse);
      expect(loaded.addSkillPromptCount, 0);
      expect(loaded.actionFailureCount, 1);
    });
  });

  group('learning notes', () {
    test('updateNotesDraft clears storageFull banner and discardNotesDraft resets draft and bumps sync version', () async {
      topics.items.add(aLearningTopic(id: 1, learningNotes: 'Saved'));
      await cubit.load();
      topics.notesFailure = FailureKind.storageFull;
      cubit.updateNotesDraft('Edited');
      await cubit.saveNotes();
      expect(
        (cubit.state as LearningTopicDetailLoadedState).notesSaveFailure,
        FailureKind.storageFull,
      );

      cubit.updateNotesDraft('Edited again');
      expect(
        (cubit.state as LearningTopicDetailLoadedState).notesSaveFailure,
        isNull,
      );

      final versionBefore =
          (cubit.state as LearningTopicDetailLoadedState).notesSyncVersion;
      cubit.discardNotesDraft();
      final loaded = cubit.state as LearningTopicDetailLoadedState;
      expect(loaded.notesDraft, 'Saved');
      expect(loaded.hasUnsavedNotes, isFalse);
      expect(loaded.notesSyncVersion, versionBefore + 1);
    });

    test('updateNotesDraft is ignored while saveNotes is in flight', () async {
      topics.items.add(aLearningTopic(id: 1, learningNotes: 'Old'));
      await cubit.load();
      cubit.updateNotesDraft('Draft A');
      topics.holdNotes = Completer<void>();

      final saving = cubit.saveNotes();
      expect(
        (cubit.state as LearningTopicDetailLoadedState).isSavingNotes,
        isTrue,
      );
      cubit.updateNotesDraft('Typed during save');
      expect(
        (cubit.state as LearningTopicDetailLoadedState).notesDraft,
        'Draft A',
      );

      topics.holdNotes!.complete();
      await saving;
      await pumpEventQueue();
      expect(
        (cubit.state as LearningTopicDetailLoadedState).notesDraft,
        'Draft A',
      );
    });

    test('saveNotes ignores clean state and in-flight calls, trims and syncs on success, and maps failures', () async {
      topics.items.add(aLearningTopic(id: 1, learningNotes: 'Old'));
      await cubit.load();

      // Clean state ignored.
      await cubit.saveNotes();
      expect(
        (cubit.state as LearningTopicDetailLoadedState).notesSavedCount,
        0,
      );

      // Save trimmed notes with in-flight guard.
      cubit.updateNotesDraft('  Trimmed note  ');
      final versionBefore =
          (cubit.state as LearningTopicDetailLoadedState).notesSyncVersion;
      topics.holdNotes = Completer<void>();
      final saving = cubit.saveNotes();
      expect(
        (cubit.state as LearningTopicDetailLoadedState).isSavingNotes,
        isTrue,
      );
      await cubit.saveNotes(); // ignored while saving
      topics.holdNotes!.complete();
      await saving;
      await pumpEventQueue();

      var loaded = cubit.state as LearningTopicDetailLoadedState;
      expect(loaded.isSavingNotes, isFalse);
      expect(loaded.notesSavedCount, 1);
      expect(loaded.notesDraft, 'Trimmed note');
      expect(loaded.hasUnsavedNotes, isFalse);
      expect(loaded.notesSyncVersion, versionBefore + 1);

      // saveFailed increments actionFailureCount and keeps draft.
      topics.holdNotes = null;
      topics.notesFailure = FailureKind.saveFailed;
      cubit.updateNotesDraft('Will fail');
      await cubit.saveNotes();
      loaded = cubit.state as LearningTopicDetailLoadedState;
      expect(loaded.actionFailureCount, 1);
      expect(loaded.notesDraft, 'Will fail');

      // notFound transitions to NotFoundState.
      topics.notesFailure = FailureKind.notFound;
      await cubit.saveNotes();
      expect(cubit.state, isA<LearningTopicDetailNotFoundState>());
    });
  });

  group('linkSkill and openLink', () {
    test(
      'linkSkill is guarded by isLinkingSkill and maps notFound and failures',
      () async {
        skills.items.add(aSkill(id: 7));
        topics.items.add(aLearningTopic(id: 1, stage: LearningStage.learned));
        await cubit.load();

        topics.holdLinkSkill = Completer<void>();
        final linking = cubit.linkSkill(7);
        expect(
          (cubit.state as LearningTopicDetailLoadedState).isLinkingSkill,
          isTrue,
        );
        await cubit.linkSkill(7); // ignored while linking
        topics.holdLinkSkill!.complete();
        await linking;
        await pumpEventQueue();

        var loaded = cubit.state as LearningTopicDetailLoadedState;
        expect(loaded.isLinkingSkill, isFalse);
        expect(loaded.detail.linkedSkill?.id, 7);

        topics.holdLinkSkill = null;
        topics.linkSkillFailure = FailureKind.saveFailed;
        await cubit.linkSkill(7);
        loaded = cubit.state as LearningTopicDetailLoadedState;
        expect(loaded.actionFailureCount, 1);

        topics.linkSkillFailure = FailureKind.notFound;
        await cubit.linkSkill(7);
        expect(cubit.state, isA<LearningTopicDetailNotFoundState>());
      },
    );

    test('openLink guards overlapping taps and increments linkFailureCount on failure', () async {
      topics.items.add(aLearningTopic(id: 1));
      await cubit.load();

      links.hold = Completer<void>();
      final opening = cubit.openLink('https://dart.dev');
      await cubit.openLink('https://flutter.dev'); // ignored while opening
      links.hold!.complete();
      await opening;
      expect(links.opened, [Uri.parse('https://dart.dev')]);

      links.hold = null;
      links.fails = true;
      await cubit.openLink('https://dart.dev');
      expect(
        (cubit.state as LearningTopicDetailLoadedState).linkFailureCount,
        1,
      );
    });
  });
}
