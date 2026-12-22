import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../domain/entities/name_order.dart';
import '../../domain/entities/skill.dart';
import '../../domain/entities/skill_groups.dart';
import '../../domain/entities/skill_level.dart';
import '../../domain/entities/skill_list_query.dart';
import '../../domain/usecases/load_skills.dart';
import '../../domain/usecases/set_skill_favorite.dart';
import '../../domain/usecases/watch_skills.dart';

part 'skills_list_state.dart';

/// The Skills list: its filters and sort, and the star on each row.
class SkillsListCubit extends Cubit<SkillsListState> {
  SkillsListCubit({
    required this._loadSkills,
    required this._watchSkills,
    required this._setFavorite,
  }) : super(const SkillsListInitialState());

  final LoadSkills _loadSkills;
  final WatchSkills _watchSkills;
  final SetSkillFavorite _setFavorite;

  final Set<int> _togglingIds = {};
  StreamSubscription<void>? _changes;
  int _reads = 0;

  /// Kept here so a query chosen before the first read still applies.
  SkillListQuery _query = const SkillListQuery();

  /// Reads the skills, and again after every change. Also the retry.
  Future<void> load() async {
    _changes ??= _watchSkills().listen((_) => _read());
    if (state is! SkillsListLoadedState) emit(const SkillsListLoadingState());
    await _read();
  }

  /// Takes the filters and sort from the sheet.
  void applyQuery(SkillListQuery query) {
    _query = query;
    final current = state;
    if (current is SkillsListLoadedState) emit(current.copyWith(query: query));
  }

  void removeLevel(SkillLevel level) => applyQuery(_query.withoutLevel(level));

  void removeTag(String tagKey) => applyQuery(_query.withoutTag(tagKey));

  void removeFavoritesOnly() => applyQuery(_query.withoutFavoritesOnly());

  void resetSort() => applyQuery(_query.withDefaultSort());

  /// Removes every filter and the sort.
  void clearAll() => applyQuery(_query.cleared());

  /// Flips the star at once and puts it back if saving fails.
  Future<void> toggleFavorite(int id) async {
    final current = state;
    if (current is! SkillsListLoadedState) return;
    final skill = current.skills.where((skill) => skill.id == id).firstOrNull;
    if (skill == null || !_togglingIds.add(id)) return;
    final isFavorite = !skill.isFavorite;
    emit(
      current.copyWith(skills: _withFavorite(current.skills, id, isFavorite)),
    );
    final result = await _setFavorite(id, isFavorite: isFavorite);
    _togglingIds.remove(id);
    final latest = state;
    if (isClosed || result is! Failed || latest is! SkillsListLoadedState) {
      return;
    }
    emit(
      latest.copyWith(
        skills: _withFavorite(latest.skills, id, !isFavorite),
        actionFailureCount: latest.actionFailureCount + 1,
      ),
    );
  }

  List<Skill> _withFavorite(List<Skill> skills, int id, bool isFavorite) => [
    for (final skill in skills)
      skill.id == id ? skill.copyWith(isFavorite: isFavorite) : skill,
  ];

  /// What is on screen stays until the new result arrives.
  Future<void> _read() async {
    final read = ++_reads;
    final skills = await _loadSkills();
    if (isClosed || read != _reads) return;
    final current = state;
    emit(switch (skills) {
      Success(:final value) => SkillsListLoadedState(
        value,
        query: _query,
        actionFailureCount: current is SkillsListLoadedState
            ? current.actionFailureCount
            : 0,
      ),
      Failed(:final failure) => SkillsListErrorState(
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
