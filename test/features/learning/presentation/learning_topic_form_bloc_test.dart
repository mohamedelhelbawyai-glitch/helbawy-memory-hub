import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/learning/domain/entities/learning_link_draft.dart';
import 'package:my_hub/features/learning/domain/entities/learning_priority.dart';
import 'package:my_hub/features/learning/domain/entities/learning_stage.dart';
import 'package:my_hub/features/learning/domain/usecases/get_learning_topic.dart';
import 'package:my_hub/features/learning/domain/usecases/save_new_learning_topic.dart';
import 'package:my_hub/features/learning/domain/usecases/update_learning_topic.dart';
import 'package:my_hub/features/learning/domain/usecases/validate_learning_topic.dart';
import 'package:my_hub/features/learning/presentation/bloc/learning_topic_form_bloc.dart';

import '../../../support/fakes.dart';
import '../../../support/learning_fakes.dart';

void main() {
  late FakeLearningTopicRepository topics;
  late TestClock clock;
  late LearningTopicFormBloc bloc;

  setUp(() {
    topics = FakeLearningTopicRepository();
    clock = TestClock();
    bloc = LearningTopicFormBloc(
      getTopic: GetLearningTopic(topics),
      saveNewTopic: SaveNewLearningTopic(topics),
      updateTopic: UpdateLearningTopic(topics),
      validate: const ValidateLearningTopic(),
      clock: clock.call,
    );
  });

  tearDown(() => bloc.close());

  LearningTopicFormEditingState editing() =>
      bloc.state as LearningTopicFormEditingState;

  Future<void> send(LearningTopicFormEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  Future<void> type(LearningTextField field, String value) =>
      send(LearningTopicFormTextChangedEvent(field, value));

  test('starts Editing with Medium priority, 1 empty link row key 0, and To learn stage', () {
    expect(editing().isNew, isTrue);
    expect(editing().draft.priority, LearningPriority.medium);
    expect(editing().draft.links, const [LearningLinkDraft(key: 0)]);
    expect(editing().draft.stage, LearningStage.toLearn);
    expect(editing().isDirty, isFalse);
    expect(editing().validation.isValid, isTrue);
  });

  test('limits title to 80 runes', () async {
    await type(LearningTextField.title, 'a' * 90);
    expect(editing().draft.title, hasLength(80));
    expect(editing().isDirty, isTrue);
  });

  test(
    'updates source, whatToCover, priority, reviewOn, links and tags',
    () async {
      await type(LearningTextField.source, 'Official docs');
      expect(editing().draft.source, 'Official docs');

      await type(LearningTextField.whatToCover, 'Isolates');
      expect(editing().draft.whatToCover, 'Isolates');

      await send(
        const LearningTopicFormPriorityChangedEvent(LearningPriority.high),
      );
      expect(editing().draft.priority, LearningPriority.high);

      await send(LearningTopicFormReviewOnChangedEvent(DateTime(2020, 1, 1)));
      expect(editing().draft.reviewOn, DateTime(2020, 1, 1));
      await send(const LearningTopicFormReviewOnChangedEvent(null));
      expect(editing().draft.reviewOn, isNull);

      // Dynamic links: add, change, remove >1 deletes key, remove sole row clears with new key.
      await send(
        const LearningTopicFormLinkChangedEvent(0, 'https://dart.dev'),
      );
      await send(const LearningTopicFormLinkAddedEvent());
      expect(editing().draft.links.length, 2);
      final secondKey = editing().draft.links[1].key;
      await send(
        LearningTopicFormLinkChangedEvent(secondKey, 'http://example.com'),
      );
      await send(const LearningTopicFormLinkRemovedEvent(0));
      expect(editing().draft.links.map((l) => l.url), ['http://example.com']);
      await send(LearningTopicFormLinkRemovedEvent(secondKey));
      expect(editing().draft.links.length, 1);
      expect(editing().draft.links.single.url, '');
      expect(editing().draft.links.single.key, isNot(secondKey));

      // Tags: trim, drop #, case-insensitive dedupe, max 8, remove.
      await send(const LearningTopicFormTagAddedEvent(' #Dart '));
      await send(const LearningTopicFormTagAddedEvent('dart'));
      expect(editing().draft.tags, ['Dart']);
      for (var i = 0; i < 10; i++) {
        await send(LearningTopicFormTagAddedEvent('t$i'));
      }
      expect(editing().draft.tags, hasLength(8));
      await send(const LearningTopicFormTagRemovedEvent('Dart'));
      expect(editing().draft.tags.contains('Dart'), isFalse);
    },
  );

  test('empty or spaces-only title refuses save with titleRequired', () async {
    await type(LearningTextField.title, '   ');
    await send(const LearningTopicFormSaveRequestedEvent());

    expect(editing().validation.titleRequired, isTrue);
    expect(editing().rejectedSaveCount, 1);
    expect(topics.created, isEmpty);
  });

  test('invalid URL flags only invalid row key; blank rows ignored and valid http/https accepted', () async {
    await type(LearningTextField.title, 'Dart');
    await send(const LearningTopicFormLinkChangedEvent(0, 'https://dart.dev'));
    await send(const LearningTopicFormLinkAddedEvent());
    final badKey = editing().draft.links[1].key;
    await send(LearningTopicFormLinkChangedEvent(badKey, 'example.com'));
    await send(const LearningTopicFormLinkAddedEvent()); // blank row
    await send(const LearningTopicFormSaveRequestedEvent());

    expect(editing().validation.titleRequired, isFalse);
    expect(editing().validation.invalidLinkKeys, {badKey});
    expect(editing().rejectedSaveCount, 1);
    expect(topics.created, isEmpty);

    // Fix invalid link to valid http:// URL with surrounding spaces.
    await send(
      LearningTopicFormLinkChangedEvent(badKey, '  http://example.com/a  '),
    );
    await send(const LearningTopicFormSaveRequestedEvent());

    final saved = bloc.state as LearningTopicFormSavedState;
    expect(saved.isNew, isTrue);
    expect(saved.offerSkillToken, isNull);
    expect(topics.created.single.resolvedLinks, [
      'https://dart.dev',
      'http://example.com/a',
    ]);
  });

  test('storageFull and saveFailed stay Editing keeping entries', () async {
    topics.createFailure = FailureKind.storageFull;
    await type(LearningTextField.title, 'Dart');
    await send(const LearningTopicFormSaveRequestedEvent());

    expect(editing().saveFailure, FailureKind.storageFull);
    expect(editing().saveFailureCount, 1);
    expect(editing().isSaving, isFalse);
    expect(editing().draft.title, 'Dart');

    topics.createFailure = FailureKind.saveFailed;
    await send(const LearningTopicFormSaveRequestedEvent());
    expect(editing().saveFailure, FailureKind.saveFailed);
    expect(editing().saveFailureCount, 2);
    expect(editing().draft.title, 'Dart');
  });

  test('repeated Save and field events while isSaving are ignored', () async {
    topics.holdSave = Completer<void>();
    await type(LearningTextField.title, 'Dart');

    bloc
      ..add(const LearningTopicFormSaveRequestedEvent())
      ..add(const LearningTopicFormSaveRequestedEvent())
      ..add(
        const LearningTopicFormTextChangedEvent(LearningTextField.title, 'X'),
      );
    await pumpEventQueue();

    expect(editing().isSaving, isTrue);
    expect(editing().draft.title, 'Dart');

    topics.holdSave!.complete();
    await pumpEventQueue();
    expect(bloc.state, isA<LearningTopicFormSavedState>());
    expect(topics.created, hasLength(1));
  });
}
