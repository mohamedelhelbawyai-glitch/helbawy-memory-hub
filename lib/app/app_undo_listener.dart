import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/clock.dart';
import '../features/certificates/presentation/bloc/certificate_deletion_cubit.dart';
import '../features/goals/presentation/bloc/goal_deletion_cubit.dart';
import '../features/learning/presentation/bloc/learning_topic_deletion_cubit.dart';
import '../features/notes/presentation/bloc/note_deletion_cubit.dart';
import '../features/skills/presentation/bloc/skill_deletion_cubit.dart';
import '../l10n/generated/app_localizations.dart';
import '../navigation/app_routes.dart';
import '../shared/blocs/app_lock/app_lock_bloc.dart';
import 'widgets/undo_message.dart';

/// Shows the offer to undo a delete wherever the owner is, only while the app is
/// unlocked. One offer shows at a time: a new delete in one area withdraws the
/// others'. A certificate, skill, goal or learning topic that is back is opened
/// when the owner was browsing; notes that are back stay where the owner is.
class AppUndoListener extends StatefulWidget {
  const AppUndoListener({
    super.key,
    required this.router,
    required this.messengerKey,
    required this.clock,
    required this.child,
  });

  final GoRouter router;
  final GlobalKey<ScaffoldMessengerState> messengerKey;
  final Clock clock;
  final Widget child;

  @override
  State<AppUndoListener> createState() => _AppUndoListenerState();
}

/// What the snack bar needs to know of an offer to undo a delete.
class _Offer {
  const _Offer({
    required this.key,
    required this.deadline,
    required this.hasUndoFailed,
    required this.message,
  });

  /// Equal for the same offer, whatever else the state counts.
  final Object key;
  final DateTime deadline;
  final bool hasUndoFailed;
  final String message;
}

/// One snack bar carrying an offer.
class _Shown {
  _Shown(this.offer);

  final _Offer offer;

  /// Whether it is on screen, rather than queued behind another message.
  bool isOnScreen = false;
  bool isDismissed = false;
}

class _AppUndoListenerState extends State<AppUndoListener> {
  _Shown? _shown;
  Object? _announced;
  bool _isSyncScheduled = false;

  CertificateDeletionCubit get _certificates =>
      context.read<CertificateDeletionCubit>();
  NoteDeletionCubit get _notes => context.read<NoteDeletionCubit>();
  GoalDeletionCubit get _goals => context.read<GoalDeletionCubit>();
  SkillDeletionCubit get _skills => context.read<SkillDeletionCubit>();
  LearningTopicDeletionCubit get _learning =>
      context.read<LearningTopicDeletionCubit>();

  /// The offer on show, if any. Only one cubit holds an offer at a time.
  _Offer? get _offer {
    final l10n = AppLocalizations.of(context);
    return switch ((
      _certificates.state,
      _notes.state,
      _goals.state,
      _skills.state,
      _learning.state,
    )) {
      (final CertificateDeletionPendingState offer, _, _, _, _) => _Offer(
        key: offer.offer,
        deadline: offer.deadline,
        hasUndoFailed: offer.undoFailureCount > 0,
        message: l10n.deletedMessage,
      ),
      (_, final NoteDeletionPendingState offer, _, _, _) => _Offer(
        key: offer.offer,
        deadline: offer.deadline,
        hasUndoFailed: offer.undoFailureCount > 0,
        message: l10n.notesDeletedManyMessage(offer.noteIds.length),
      ),
      (_, _, final GoalDeletionPendingState offer, _, _) => _Offer(
        key: offer.offer,
        deadline: offer.deadline,
        hasUndoFailed: offer.undoFailureCount > 0,
        message: l10n.deletedMessage,
      ),
      (_, _, _, final SkillDeletionPendingState offer, _) => _Offer(
        key: offer.offer,
        deadline: offer.deadline,
        hasUndoFailed: offer.undoFailureCount > 0,
        message: l10n.deletedMessage,
      ),
      (_, _, _, _, final LearningTopicDeletionPendingState offer) => _Offer(
        key: offer.offer,
        deadline: offer.deadline,
        hasUndoFailed: offer.undoFailureCount > 0,
        message: l10n.deletedMessage,
      ),
      _ => null,
    };
  }

  void _undo() {
    if (_certificates.state is CertificateDeletionPendingState) {
      _certificates.undo();
    } else if (_notes.state is NoteDeletionPendingState) {
      _notes.undo();
    } else if (_goals.state is GoalDeletionPendingState) {
      _goals.undo();
    } else if (_skills.state is SkillDeletionPendingState) {
      _skills.undo();
    } else {
      _learning.undo();
    }
  }

  void _expire() {
    _certificates.expire();
    _notes.expire();
    _goals.expire();
    _skills.expire();
    _learning.expire();
  }

  ScaffoldMessengerState? get _messenger => widget.messengerKey.currentState;

  String get _location {
    final matches = widget.router.routerDelegate.currentConfiguration;
    return matches.isEmpty ? '' : matches.last.matchedLocation;
  }

  bool get _isUnlocked {
    final lock = context.read<AppLockBloc>().state;
    return lock is AppLockLoadedState &&
        !lock.isLocked &&
        _location != AppRoutes.lock;
  }

  @override
  void initState() {
    super.initState();
    widget.router.routerDelegate.addListener(_scheduleSync);
  }

  @override
  void dispose() {
    widget.router.routerDelegate.removeListener(_scheduleSync);
    super.dispose();
  }

  /// The lock route comes and goes a frame after the lock changes.
  void _scheduleSync() {
    if (_isSyncScheduled) return;
    _isSyncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isSyncScheduled = false;
      if (mounted) _sync();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _sync() {
    final offer = _offer;
    if (offer == null) return _withdraw();
    if (!_isUnlocked || _shown?.offer.key == offer.key) return;
    if (!widget.clock().isBefore(offer.deadline)) return _expire();
    _show(offer);
  }

  bool _isStillOffered(_Offer shown) => _offer?.key == shown.key;

  /// A new offer replaces whatever message is up. One that returns after being
  /// replaced waits behind the message that took its place.
  void _show(_Offer offer) {
    final messenger = _messenger;
    if (messenger == null) return;
    if (_announced != offer.key) {
      _announced = offer.key;
      messenger.clearSnackBars();
    }
    final shown = _shown = _Shown(offer);
    final remaining = offer.deadline.difference(widget.clock());
    final controller = messenger.showSnackBar(
      SnackBar(
        duration: remaining,
        persist: false,
        padding: EdgeInsets.zero,
        content: UndoMessage(
          message: offer.message,
          hasUndoFailed: offer.hasUndoFailed,
          remaining: () => offer.deadline.difference(widget.clock()),
          onShown: () => _confirm(shown),
          onUndo: () {
            messenger.hideCurrentSnackBar(reason: SnackBarClosedReason.action);
            _undo();
          },
        ),
      ),
    );
    controller.closed.then((reason) => _onClosed(shown, reason));
  }

  /// A queued offer may have run out before its turn came.
  void _confirm(_Shown shown) {
    shown.isOnScreen = true;
    if (!mounted || shown.isDismissed || _isStillOffered(shown.offer)) return;
    shown.isDismissed = true;
    _messenger?.removeCurrentSnackBar();
  }

  void _onClosed(_Shown shown, SnackBarClosedReason reason) {
    shown.isOnScreen = false;
    if (!mounted || !identical(_shown, shown)) return;
    final wasReplaced =
        reason == SnackBarClosedReason.hide ||
        reason == SnackBarClosedReason.remove;
    if (wasReplaced) {
      _shown = null;
      _scheduleSync();
    }
  }

  void _withdraw() {
    final shown = _shown;
    _shown = null;
    _announced = null;
    if (shown == null || !shown.isOnScreen || shown.isDismissed) return;
    shown.isDismissed = true;
    _messenger?.hideCurrentSnackBar();
  }

  void _onCertificatesChanged(
    BuildContext context,
    CertificateDeletionState state,
  ) {
    if (state is CertificateDeletionPendingState) {
      _notes.clear();
      _goals.clear();
      _skills.clear();
      _learning.clear();
    }
    if (state case CertificateDeletionRestoredState(:final certificateId)) {
      if (_isUnlocked &&
          _isBrowsingFor(
            _location,
            list: AppRoutes.certificates,
            detail: AppRoutes.certificate,
          )) {
        widget.router.go(AppRoutes.certificate(certificateId));
      }
    }
    _scheduleSync();
  }

  void _onNotesChanged(BuildContext context, NoteDeletionState state) {
    if (state is NoteDeletionPendingState) {
      _certificates.clear();
      _goals.clear();
      _skills.clear();
      _learning.clear();
    }
    _scheduleSync();
  }

  void _onGoalsChanged(BuildContext context, GoalDeletionState state) {
    if (state is GoalDeletionPendingState) {
      _certificates.clear();
      _notes.clear();
      _skills.clear();
      _learning.clear();
    }
    if (state case GoalDeletionRestoredState(:final goalId)) {
      if (_isUnlocked &&
          _isBrowsingFor(
            _location,
            list: AppRoutes.goals,
            detail: AppRoutes.goal,
          )) {
        widget.router.go(AppRoutes.goal(goalId));
      }
    }
    _scheduleSync();
  }

  void _onSkillsChanged(BuildContext context, SkillDeletionState state) {
    if (state is SkillDeletionPendingState) {
      _certificates.clear();
      _notes.clear();
      _goals.clear();
      _learning.clear();
    }
    if (state case SkillDeletionRestoredState(:final skillId)) {
      if (_isUnlocked &&
          _isBrowsingFor(
            _location,
            list: AppRoutes.skills,
            detail: AppRoutes.skill,
          )) {
        widget.router.go(AppRoutes.skill(skillId));
      }
    }
    _scheduleSync();
  }

  void _onLearningChanged(
    BuildContext context,
    LearningTopicDeletionState state,
  ) {
    if (state is LearningTopicDeletionPendingState) {
      _certificates.clear();
      _notes.clear();
      _goals.clear();
      _skills.clear();
    }
    if (state case LearningTopicDeletionRestoredState(:final topicId)) {
      if (_isUnlocked &&
          _isBrowsingFor(
            _location,
            list: AppRoutes.learning,
            detail: AppRoutes.learningTopic,
          )) {
        widget.router.go(AppRoutes.learningTopic(topicId));
      }
    }
    _scheduleSync();
  }

  /// Home, Settings, the area's list or one of its detail screens. Elsewhere,
  /// such as the form, the viewer or a PIN screen, Undo restores and stays.
  bool _isBrowsingFor(
    String location, {
    required String list,
    required String Function(int id) detail,
  }) {
    if ([AppRoutes.home, AppRoutes.settings, list].contains(location)) {
      return true;
    }
    final id = int.tryParse(location.split('/').last);
    return id != null && location == detail(id);
  }

  void _reportFailedDelete(BuildContext context, Object _) {
    _messenger
      ?..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).couldNotSave)),
      );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<CertificateDeletionCubit, CertificateDeletionState>(
          listenWhen: (before, after) =>
              after.deleteFailureCount > before.deleteFailureCount,
          listener: _reportFailedDelete,
        ),
        BlocListener<CertificateDeletionCubit, CertificateDeletionState>(
          listener: _onCertificatesChanged,
        ),
        BlocListener<NoteDeletionCubit, NoteDeletionState>(
          listenWhen: (before, after) =>
              after.deleteFailureCount > before.deleteFailureCount,
          listener: _reportFailedDelete,
        ),
        BlocListener<NoteDeletionCubit, NoteDeletionState>(
          listener: _onNotesChanged,
        ),
        BlocListener<GoalDeletionCubit, GoalDeletionState>(
          listenWhen: (before, after) =>
              after.deleteFailureCount > before.deleteFailureCount,
          listener: _reportFailedDelete,
        ),
        BlocListener<GoalDeletionCubit, GoalDeletionState>(
          listener: _onGoalsChanged,
        ),
        BlocListener<SkillDeletionCubit, SkillDeletionState>(
          listenWhen: (before, after) =>
              after.deleteFailureCount > before.deleteFailureCount,
          listener: _reportFailedDelete,
        ),
        BlocListener<SkillDeletionCubit, SkillDeletionState>(
          listener: _onSkillsChanged,
        ),
        BlocListener<LearningTopicDeletionCubit, LearningTopicDeletionState>(
          listenWhen: (before, after) =>
              after.deleteFailureCount > before.deleteFailureCount,
          listener: _reportFailedDelete,
        ),
        BlocListener<LearningTopicDeletionCubit, LearningTopicDeletionState>(
          listener: _onLearningChanged,
        ),
        BlocListener<AppLockBloc, AppLockState>(
          listener: (context, state) => _scheduleSync(),
        ),
      ],
      child: widget.child,
    );
  }
}
