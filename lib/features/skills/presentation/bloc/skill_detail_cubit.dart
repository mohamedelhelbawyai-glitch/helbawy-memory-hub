import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../domain/entities/skill_detail.dart';
import '../../domain/usecases/get_skill.dart';
import '../../domain/usecases/set_skill_favorite.dart';
import '../../domain/usecases/watch_skills.dart';

part 'skill_detail_state.dart';

/// One skill with its linked certificates and its star. Re-reads after every
/// change, including a linked certificate being deleted or restored.
class SkillDetailCubit extends Cubit<SkillDetailState> {
  SkillDetailCubit(
    this._id, {
    required this._getSkill,
    required this._watchSkills,
    required this._setFavorite,
  }) : super(const SkillDetailInitialState());

  final int _id;
  final GetSkill _getSkill;
  final WatchSkills _watchSkills;
  final SetSkillFavorite _setFavorite;
  StreamSubscription<void>? _changes;

  bool _isTogglingFavorite = false;
  int _reads = 0;

  Future<void> load() async {
    _changes ??= _watchSkills().listen((_) => _read());
    if (state is! SkillDetailLoadedState) {
      emit(const SkillDetailLoadingState());
    }
    await _read();
  }

  /// Flips the star at once and puts it back if saving fails.
  Future<void> toggleFavorite() async {
    final current = state;
    if (current is! SkillDetailLoadedState || _isTogglingFavorite) return;
    _isTogglingFavorite = true;
    final isFavorite = !current.detail.skill.isFavorite;
    emit(current.copyWith(detail: _withFavorite(current.detail, isFavorite)));
    final result = await _setFavorite(_id, isFavorite: isFavorite);
    _isTogglingFavorite = false;
    final latest = state;
    if (result is! Failed || isClosed || latest is! SkillDetailLoadedState) {
      return;
    }
    emit(
      latest.copyWith(
        detail: _withFavorite(latest.detail, !isFavorite),
        actionFailureCount: latest.actionFailureCount + 1,
      ),
    );
  }

  SkillDetail _withFavorite(SkillDetail detail, bool isFavorite) => SkillDetail(
    detail.skill.copyWith(isFavorite: isFavorite),
    detail.linkedCertificates,
  );

  /// A reload keeps the failure count on screen.
  Future<void> _read() async {
    final read = ++_reads;
    final result = await _getSkill(_id);
    if (isClosed || read != _reads) return;
    final current = state;
    emit(switch (result) {
      Success(:final value) =>
        current is SkillDetailLoadedState
            ? current.copyWith(detail: value)
            : SkillDetailLoadedState(value),
      Failed(failure: Failure(kind: FailureKind.notFound)) =>
        const SkillDetailNotFoundState(),
      Failed(:final failure) => SkillDetailErrorState(
        message: failure.kind.name,
        exception: failure.exception,
        stackTrace: failure.stackTrace,
      ),
    });
  }

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }
}
