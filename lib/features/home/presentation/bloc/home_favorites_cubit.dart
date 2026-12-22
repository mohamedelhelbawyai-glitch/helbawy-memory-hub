import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../../../shared/entry_catalog/domain/entities/indexed_entry.dart';
import '../../../../shared/entry_catalog/domain/usecases/watch_favorites.dart';

part 'home_favorites_state.dart';

/// The Favorites section of Home: starred entries of every type.
class HomeFavoritesCubit extends Cubit<HomeFavoritesState> {
  HomeFavoritesCubit(this._watchFavorites)
    : super(const HomeFavoritesInitialState());

  final WatchFavorites _watchFavorites;
  StreamSubscription<Result<List<IndexedEntry>>>? _subscription;

  /// Follows the favorites. Also the retry after an error.
  void load() {
    emit(const HomeFavoritesLoadingState());
    unawaited(_subscription?.cancel());
    _subscription = _watchFavorites().listen((result) {
      if (!isClosed) emit(_stateOf(result));
    });
  }

  HomeFavoritesState _stateOf(Result<List<IndexedEntry>> result) =>
      switch (result) {
        Success(value: []) => const HomeFavoritesEmptyState(),
        Success(:final value) => HomeFavoritesLoadedState(value),
        Failed(:final failure) => HomeFavoritesErrorState(
          message: failure.kind.name,
          exception: failure.exception,
          stackTrace: failure.stackTrace,
        ),
      };

  @override
  Future<void> close() async {
    unawaited(_subscription?.cancel());
    return super.close();
  }
}
