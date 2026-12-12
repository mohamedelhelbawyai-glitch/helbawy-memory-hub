import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/learning/domain/entities/learning_stage.dart';
import 'package:my_hub/features/learning/domain/entities/learning_stage_change.dart';

void main() {
  final now = DateTime(2026, 12, 12, 10);
  final earlier = DateTime(2026, 11, 1, 9);

  group('LearningStageChange.dateFor', () {
    test('keeping the same stage preserves null when never changed', () {
      expect(
        LearningStageChange.dateFor(
          newStage: LearningStage.toLearn,
          previousStage: LearningStage.toLearn,
          previousDate: null,
          now: now,
        ),
        isNull,
      );
    });

    test('keeping the same stage preserves an earlier change date', () {
      expect(
        LearningStageChange.dateFor(
          newStage: LearningStage.learning,
          previousStage: LearningStage.learning,
          previousDate: earlier,
          now: now,
        ),
        equals(earlier),
      );
    });

    test('changing to a different stage records now when previously null', () {
      expect(
        LearningStageChange.dateFor(
          newStage: LearningStage.learning,
          previousStage: LearningStage.toLearn,
          previousDate: null,
          now: now,
        ),
        equals(now),
      );
    });

    test('changing to another stage updates an earlier change date to now', () {
      expect(
        LearningStageChange.dateFor(
          newStage: LearningStage.learned,
          previousStage: LearningStage.learning,
          previousDate: earlier,
          now: now,
        ),
        equals(now),
      );
    });

    test('moving back from learned records now', () {
      expect(
        LearningStageChange.dateFor(
          newStage: LearningStage.toLearn,
          previousStage: LearningStage.learned,
          previousDate: earlier,
          now: now,
        ),
        equals(now),
      );
    });
  });
}
