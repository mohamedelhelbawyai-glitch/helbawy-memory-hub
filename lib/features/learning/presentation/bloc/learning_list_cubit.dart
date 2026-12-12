import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../domain/entities/learning_list_query.dart';
import '../../domain/entities/learning_priority.dart';
import '../../domain/entities/learning_stage.dart';
import '../../domain/entities/learning_title_order.dart';
import '../../domain/entities/learning_topic.dart';
import '../../domain/usecases/load_learning_topics.dart';
import '../../domain/usecases/set_learning_topic_favorite.dart';
import '../../domain/usecases/watch_learning_topics.dart';

part 'learning_list_state.dart';

/// The To learn list: one stage tab, its counts, filters, sort, and row star.
class LearningListCubit extends Cubit<LearningListState> {
  LearningListCubit({
    required this._loadTopics,
    required this._watchTopics,
    required this._setFavorite,
  }) : super(const LearningListInitialState());

  final LoadLearningTopics _loadTopics;
  final WatchLearningTopics _watchTopics;
  final SetLearningTopicFavorite _setFavorite;

  final Set<int> _togglingIds = {};
  StreamSubscription<void>? _changes;
  int _reads = 0;

  /// Kept here so a stage chosen before the first read still applies.
  LearningListQuery _query = const LearningListQuery();

  /// Reads the topics, and again after every change. Also the retry.
  Future<void> load() async {
    _changes ??= _watchTopics().listen((_) => _read());
    if (state is! LearningListLoadedState) {
      emit(const LearningListLoadingState());
    }
    await _read();
  }

  /// Switches stage tab while keeping active filters and sort.
  void selectStage(LearningStage stage) => _show(_query.copyWith(stage: stage));

  /// Applies filters and sort from the sheet while keeping the selected tab.
  void applyQuery(LearningListQuery query) =>
      _show(query.copyWith(stage: _query.stage));

  void removePriority(LearningPriority priority) =>
      _show(_query.withoutPriority(priority));

  void removeTag(String tagKey) => _show(_query.withoutTag(tagKey));

  void removeFavoritesOnly() => _show(_query.withoutFavoritesOnly());

  void resetSort() => _show(_query.withDefaultSort());

  /// Keeps the selected stage and clears all filters and sort.
  void clearAll() => _show(_query.cleared());

  void _show(LearningListQuery query) {
    _query = query;
    final current = state;
    if (current is LearningListLoadedState) {
      emit(current.copyWith(query: _query));
    }
  }

  /// Flips the star at once and puts it back if saving fails.
  Future<void> toggleFavorite(int id) async {
    final current = state;
    if (current is! LearningListLoadedState) return;
    final topic = current.topics.where((topic) => topic.id == id).firstOrNull;
    if (topic == null || !_togglingIds.add(id)) return;
    final isFavorite = !topic.isFavorite;
    emit(
      current.copyWith(topics: _withFavorite(current.topics, id, isFavorite)),
    );
    final result = await _setFavorite(id, isFavorite: isFavorite);
    _togglingIds.remove(id);
    final latest = state;
    if (isClosed || result is! Failed || latest is! LearningListLoadedState) {
      return;
    }
    emit(
      latest.copyWith(
        topics: _withFavorite(latest.topics, id, !isFavorite),
        actionFailureCount: latest.actionFailureCount + 1,
      ),
    );
  }

  List<LearningTopic> _withFavorite(
    List<LearningTopic> topics,
    int id,
    bool isFavorite,
  ) => [
    for (final topic in topics)
      topic.id == id ? topic.copyWith(isFavorite: isFavorite) : topic,
  ];

  /// What is on screen stays until the new result arrives.
  Future<void> _read() async {
    final read = ++_reads;
    final topics = await _loadTopics();
    if (isClosed || read != _reads) return;
    final current = state;
    emit(switch (topics) {
      Success(:final value) => LearningListLoadedState(
        value,
        query: _query,
        actionFailureCount: current is LearningListLoadedState
            ? current.actionFailureCount
            : 0,
      ),
      Failed(:final failure) => LearningListErrorState(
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
