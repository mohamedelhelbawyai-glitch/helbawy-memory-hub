import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/learning/domain/entities/learning_link_draft.dart';
import 'package:my_hub/features/learning/domain/entities/learning_stage.dart';
import 'package:my_hub/features/learning/domain/usecases/get_learning_topic.dart';
import 'package:my_hub/features/learning/domain/usecases/save_new_learning_topic.dart';
import 'package:my_hub/features/learning/domain/usecases/update_learning_topic.dart';
import 'package:my_hub/features/learning/domain/usecases/validate_learning_topic.dart';
import 'package:my_hub/features/learning/presentation/bloc/learning_topic_form_bloc.dart';

import '../../../support/fakes.dart';
import '../../../support/learning_fakes.dart';
import '../../../support/skill_fakes.dart';

void main() {
  late FakeLearningTopicRepository topics;
  late FakeSkillRepository skills;
  late TestClock clock;

  LearningTopicFormBloc build(int id) => LearningTopicFormBloc(
    topicId: id,
    getTopic: GetLearningTopic(topics),
    saveNewTopic: SaveNewLearningTopic(topics),
    updateTopic: UpdateLearningTopic(topics),
    validate: const ValidateLearningTopic(),
    clock: clock.call,
  );

  setUp(() {
    topics = FakeLearningTopicRepository();
    skills = FakeSkillRepository();
    topics.followSkills(skills);
    clock = TestClock();
  });

  Future<void> send(
    LearningTopicFormBloc bloc,
    LearningTopicFormEvent event,
  ) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  test('Started loads topic fields and links (or 1 empty row if none) and excludes learningNotes', () async {
    topics.items.add(
      aLearningTopic(
        id: 1,
        title: 'Dart',
        source: 'Docs',
        whatToCover: 'Isolates',
        resourceLinks: const [],
        learningNotes: 'Kept on detail',
      ),
    );
    final bloc = build(1);
    addTearDown(bloc.close);

    expect(bloc.state, isA<LearningTopicFormLoadingState>());
    await send(bloc, const LearningTopicFormStartedEvent());

    final editing = bloc.state as LearningTopicFormEditingState;
    expect(editing.isNew, isFalse);
    expect(editing.isDirty, isFalse);
    expect(editing.draft.title, 'Dart');
    expect(editing.draft.links, const [LearningLinkDraft(key: 0)]);
  });

  test('NotFound on missing topic and LoadError → retry → Editing', () async {
    final missing = build(404);
    addTearDown(missing.close);
    await send(missing, const LearningTopicFormStartedEvent());
    expect(missing.state, isA<LearningTopicFormNotFoundState>());

    topics.items.add(aLearningTopic(id: 1));
    topics.isUnreadable = true;
    final bloc = build(1);
    addTearDown(bloc.close);
    await send(bloc, const LearningTopicFormStartedEvent());
    expect(bloc.state, isA<LearningTopicFormLoadErrorState>());

    topics.isUnreadable = false;
    await send(bloc, const LearningTopicFormStartedEvent());
    expect(bloc.state, isA<LearningTopicFormEditingState>());
  });

  test('unchanged Save emits Closed without writing', () async {
    topics.items.add(aLearningTopic(id: 1, title: 'Dart'));
    final bloc = build(1);
    addTearDown(bloc.close);
    await send(bloc, const LearningTopicFormStartedEvent());

    await send(bloc, const LearningTopicFormSaveRequestedEvent());

    expect(bloc.state, const LearningTopicFormClosedState(topicId: 1));
    expect(topics.updated, isEmpty);
  });

  test(
    'cleared title or invalid link shows validation errors and saves nothing',
    () async {
      topics.items.add(aLearningTopic(id: 1, title: 'Dart'));
      final bloc = build(1);
      addTearDown(bloc.close);
      await send(bloc, const LearningTopicFormStartedEvent());

      await send(
        bloc,
        const LearningTopicFormTextChangedEvent(LearningTextField.title, '  '),
      );
      await send(bloc, const LearningTopicFormLinkChangedEvent(0, 'bad-url'));
      await send(bloc, const LearningTopicFormSaveRequestedEvent());

      final editing = bloc.state as LearningTopicFormEditingState;
      expect(editing.validation.titleRequired, isTrue);
      expect(editing.validation.invalidLinkKeys, {0});
      expect(topics.updated, isEmpty);
    },
  );

  test(
    'Stage changed to Learned when unlinked sets non-null offerSkillToken',
    () async {
      topics.items.add(aLearningTopic(id: 1, stage: LearningStage.learning));
      final bloc = build(1);
      addTearDown(bloc.close);
      await send(bloc, const LearningTopicFormStartedEvent());

      await send(
        bloc,
        const LearningTopicFormStageChangedEvent(LearningStage.learned),
      );
      await send(bloc, const LearningTopicFormSaveRequestedEvent());

      final saved = bloc.state as LearningTopicFormSavedState;
      expect(saved.isNew, isFalse);
      expect(saved.topicId, 1);
      expect(saved.offerSkillToken, clock.now.millisecondsSinceEpoch);
    },
  );

  test('offerSkillToken is null when already linked, already Learned, or moved to non-Learned', () async {
    // 1. Already has visible linked skill.
    skills.items.add(aSkill(id: 7));
    topics.items.add(
      aLearningTopic(id: 1, stage: LearningStage.learning, linkedSkillId: 7),
    );
    final linkedBloc = build(1);
    addTearDown(linkedBloc.close);
    await send(linkedBloc, const LearningTopicFormStartedEvent());
    await send(
      linkedBloc,
      const LearningTopicFormStageChangedEvent(LearningStage.learned),
    );
    await send(linkedBloc, const LearningTopicFormSaveRequestedEvent());
    expect(
      (linkedBloc.state as LearningTopicFormSavedState).offerSkillToken,
      isNull,
    );

    // 2. Already Learned (only title changed).
    topics.items.add(aLearningTopic(id: 2, stage: LearningStage.learned));
    final learnedBloc = build(2);
    addTearDown(learnedBloc.close);
    await send(learnedBloc, const LearningTopicFormStartedEvent());
    await send(
      learnedBloc,
      const LearningTopicFormTextChangedEvent(
        LearningTextField.title,
        'Dart 3',
      ),
    );
    await send(learnedBloc, const LearningTopicFormSaveRequestedEvent());
    expect(
      (learnedBloc.state as LearningTopicFormSavedState).offerSkillToken,
      isNull,
    );

    // 3. Stage changed to Learning (not Learned).
    topics.items.add(aLearningTopic(id: 3, stage: LearningStage.toLearn));
    final learningBloc = build(3);
    addTearDown(learningBloc.close);
    await send(learningBloc, const LearningTopicFormStartedEvent());
    await send(
      learningBloc,
      const LearningTopicFormStageChangedEvent(LearningStage.learning),
    );
    await send(learningBloc, const LearningTopicFormSaveRequestedEvent());
    expect(
      (learningBloc.state as LearningTopicFormSavedState).offerSkillToken,
      isNull,
    );
  });

  test('notFound on save emits NotFound; save failure keeps entries', () async {
    topics.items.add(aLearningTopic(id: 1, title: 'Dart'));
    final bloc = build(1);
    addTearDown(bloc.close);
    await send(bloc, const LearningTopicFormStartedEvent());

    await send(
      bloc,
      const LearningTopicFormTextChangedEvent(
        LearningTextField.title,
        'Dart 3',
      ),
    );
    topics.updateFailure = FailureKind.saveFailed;
    await send(bloc, const LearningTopicFormSaveRequestedEvent());

    final editing = bloc.state as LearningTopicFormEditingState;
    expect(editing.saveFailure, FailureKind.saveFailed);
    expect(editing.draft.title, 'Dart 3');

    topics.updateFailure = null;
    await topics.delete(1);
    await send(bloc, const LearningTopicFormSaveRequestedEvent());
    expect(bloc.state, isA<LearningTopicFormNotFoundState>());
  });
}
