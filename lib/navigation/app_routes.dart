import '../shared/entry_catalog/domain/entities/entry_type.dart';
import '../shared/goal_overview/domain/entities/goal_status.dart';

/// Route paths for the app. Use these constants instead of raw strings.
abstract final class AppRoutes {
  static const home = '/';
  static const settings = '/settings';
  static const recentlyDeleted = '$settings/recently-deleted';
  static const backup = '$settings/backup';
  static const exportBackup = '$backup/export';
  static const restoreBackup = '$backup/restore';
  static const welcome = '/welcome';
  static const lock = '/lock';
  static const pinSetup = '/pin/setup';
  static const pinVerify = '/pin/verify';
  static const loading = '/loading';
  static const storageError = '/storage-error';
  static const search = '/search';
  static const tags = '/tags';
  static const certificates = '/certificates';
  static const certificateNew = '$certificates/new';

  static String certificate(int id) => '$certificates/$id';

  static String certificateEdit(int id) => '${certificate(id)}/edit';

  static String certificateFile(int id) => '${certificate(id)}/file';

  static const notes = '/notes';
  static const noteNew = '$notes/new';

  static String note(int id) => '$notes/$id';

  static String noteEdit(int id, {bool focusBody = false}) =>
      '${note(id)}/edit${focusBody ? '?focus=body' : ''}';

  static const goals = '/goals';
  static const goalNew = '$goals/new';

  static String goal(int id) => '$goals/$id';

  static String goalEdit(int id) => '${goal(id)}/edit';

  static const skills = '/skills';
  static const skillNew = '$skills/new';

  static String skill(int id) => '$skills/$id';

  static String skillEdit(int id) => '${skill(id)}/edit';

  static const learning = '/learning';
  static const learningNew = '$learning/new';

  static String learningTopic(int id, {int? offerSkillToken}) =>
      offerSkillToken == null
      ? '$learning/$id'
      : '$learning/$id?$_offerSkill=$offerSkillToken';

  static String learningTopicEdit(int id) => '${learningTopic(id)}/edit';

  static const _created = 'created';
  static const _offerSkill = 'offerSkill';

  /// The list after a new topic is saved, selecting the `To learn` tab.
  static String learningCreated(int topicId) => '$learning?$_created=$topicId';

  static int? learningCreatedOf(Map<String, String> query) =>
      int.tryParse(query[_created] ?? '');

  static int? learningOfferSkillOf(Map<String, String> query) =>
      int.tryParse(query[_offerSkill] ?? '');

  static const _status = 'status';
  static const _goal = 'goal';

  /// The list after a new goal is saved, on that goal's tab.
  static String goalsShowing(GoalStatus status, {required int goalId}) =>
      '$goals?$_status=${status.name}&$_goal=$goalId';

  /// The tab and goal asked for by [goalsShowing]; null when either is
  /// missing or unknown.
  static ({GoalStatus status, int goalId})? goalsShowingOf(
    Map<String, String> query,
  ) {
    final status = GoalStatus.values.asNameMap()[query[_status]];
    final goalId = int.tryParse(query[_goal] ?? '');
    if (status == null || goalId == null) return null;
    return (status: status, goalId: goalId);
  }

  /// Everything carrying [label], across all types.
  static String tag(String label) => '$tags/${Uri.encodeComponent(label)}';

  /// The detail screen of an entry of any type.
  static String entry(EntryType type, int id) => switch (type) {
    EntryType.certificate => certificate(id),
    EntryType.note => note(id),
    EntryType.goal => goal(id),
  };

  static const _purpose = 'purpose';

  static String pinVerifyFor(PinPurpose purpose) =>
      '$pinVerify?$_purpose=${purpose.name}';

  static PinPurpose pinPurposeOf(Map<String, String> query) =>
      PinPurpose.values.asNameMap()[query[_purpose]] ?? PinPurpose.turnOff;
}

/// Why the owner is asked for the current PIN.
enum PinPurpose { turnOff, change }
