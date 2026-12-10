import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../../../shared/goal_overview/domain/entities/goal_status.dart';
import '../../domain/entities/goal.dart';
import '../../domain/entities/goal_list_query.dart';
import '../../domain/usecases/load_goals.dart';
import '../../domain/usecases/set_goal_favorite.dart';
import '../../domain/usecases/watch_goals.dart';

part 'goals_list_state.dart';

/// The Goals list: one status tab, its counts, search, filters and sort, and
/// the star on each row.
class GoalsListCubit extends Cubit<GoalsListState> {
  GoalsListCubit({
    required this._loadGoals,
    required this._watchGoals,
    required this._setFavorite,
  }) : super(const GoalsListInitialState());

  final LoadGoals _loadGoals;
  final WatchGoals _watchGoals;
  final SetGoalFavorite _setFavorite;

  final Set<int> _togglingIds = {};
  StreamSubscription<void>? _changes;
  int _reads = 0;

  /// Kept here so a tab or search chosen before the first read still applies.
  GoalListQuery _query = const GoalListQuery();

  /// Reads the goals, and again after every change. Also the retry.
  Future<void> load() async {
    _changes ??= _watchGoals().listen((_) => _read());
    if (state is! GoalsListLoadedState) emit(const GoalsListLoadingState());
    await _read();
  }

  /// Shows the [status] tab.
  void selectStatus(GoalStatus status) {
    _show(_query.copyWith(status: status));
  }

  /// Shows the goals of the tab whose title or tags contain [text].
  void search(String text) => _show(_query.copyWith(search: text));

  /// Takes the filters and sort from the sheet; keeps the tab and the search.
  void applyQuery(GoalListQuery query) =>
      _show(query.copyWith(status: _query.status, search: _query.search));

  void removeFavoritesOnly() => _show(_query.copyWith(favoritesOnly: false));

  void removeTag(String tag) =>
      _show(_query.copyWith(tags: {..._query.tags}..remove(tag)));

  void resetSort() => _show(_query.copyWith(sort: GoalSort.recentlyUpdated));

  /// Drops filters and sort; keeps the search.
  void clearFilters() => _show(_query.withoutFilters());

  /// Drops filters, sort and the search.
  void clearAll() => _show(_query.cleared());

  void _show(GoalListQuery query) {
    _query = query;
    final current = state;
    if (current is GoalsListLoadedState) emit(current.copyWith(query: _query));
  }

  /// Flips the star at once and puts it back if saving fails.
  Future<void> toggleFavorite(int id) async {
    final current = state;
    if (current is! GoalsListLoadedState) return;
    final goal = current.goals.where((goal) => goal.id == id).firstOrNull;
    if (goal == null || !_togglingIds.add(id)) return;
    final isFavorite = !goal.isFavorite;
    emit(current.copyWith(goals: _withFavorite(current.goals, id, isFavorite)));
    final result = await _setFavorite(id, isFavorite: isFavorite);
    _togglingIds.remove(id);
    final latest = state;
    if (isClosed || result is! Failed || latest is! GoalsListLoadedState) {
      return;
    }
    emit(
      latest.copyWith(
        goals: _withFavorite(latest.goals, id, !isFavorite),
        actionFailureCount: latest.actionFailureCount + 1,
      ),
    );
  }

  List<Goal> _withFavorite(List<Goal> goals, int id, bool isFavorite) => [
    for (final goal in goals)
      goal.id == id ? goal.copyWith(isFavorite: isFavorite) : goal,
  ];

  /// What is on screen stays until the new result arrives.
  Future<void> _read() async {
    final read = ++_reads;
    final goals = await _loadGoals();
    if (isClosed || read != _reads) return;
    final current = state;
    emit(switch (goals) {
      Success(:final value) => GoalsListLoadedState(
        value,
        query: _query,
        actionFailureCount: current is GoalsListLoadedState
            ? current.actionFailureCount
            : 0,
      ),
      Failed(:final failure) => GoalsListErrorState(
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
