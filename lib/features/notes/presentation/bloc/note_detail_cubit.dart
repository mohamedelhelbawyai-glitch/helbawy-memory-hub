import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../domain/entities/note.dart';
import '../../domain/usecases/get_note.dart';
import '../../domain/usecases/open_note_link.dart';
import '../../domain/usecases/set_note_favorite.dart';
import '../../domain/usecases/watch_notes.dart';

part 'note_detail_state.dart';

/// One note and what can be done with it.
class NoteDetailCubit extends Cubit<NoteDetailState> {
  NoteDetailCubit(
    this._id, {
    required this._getNote,
    required this._watchNotes,
    required this._setFavorite,
    required this._openLink,
  }) : super(const NoteDetailInitialState());

  final int _id;
  final GetNote _getNote;
  final WatchNotes _watchNotes;
  final SetNoteFavorite _setFavorite;
  final OpenNoteLink _openLink;
  StreamSubscription<void>? _changes;

  bool _isTogglingFavorite = false;
  int _reads = 0;

  Future<void> load() async {
    _changes ??= _watchNotes().listen((_) => _read());
    if (state is! NoteDetailLoadedState) {
      emit(const NoteDetailLoadingState());
    }
    await _read();
  }

  /// Flips the star at once and puts it back if saving fails.
  Future<void> toggleFavorite() async {
    final current = state;
    if (current is! NoteDetailLoadedState || _isTogglingFavorite) return;
    _isTogglingFavorite = true;
    final isFavorite = !current.note.isFavorite;
    emit(current.copyWith(note: current.note.copyWith(isFavorite: isFavorite)));
    final result = await _setFavorite(_id, isFavorite: isFavorite);
    _isTogglingFavorite = false;
    final latest = state;
    if (result is! Failed || isClosed || latest is! NoteDetailLoadedState) {
      return;
    }
    emit(
      latest.copyWith(
        note: latest.note.copyWith(isFavorite: !isFavorite),
        failedAction: NoteDetailAction.favorite,
        actionFailureCount: latest.actionFailureCount + 1,
      ),
    );
  }

  Future<void> openLink(Uri uri) async {
    final result = await _openLink(uri);
    final current = state;
    if (result is! Failed || isClosed || current is! NoteDetailLoadedState) {
      return;
    }
    emit(
      current.copyWith(
        failedAction: NoteDetailAction.openLink,
        actionFailureCount: current.actionFailureCount + 1,
      ),
    );
  }

  Future<void> _read() async {
    final read = ++_reads;
    final result = await _getNote(_id);
    if (isClosed || read != _reads) return;
    emit(switch (result) {
      Success(:final value) => NoteDetailLoadedState(value),
      Failed(failure: Failure(kind: FailureKind.notFound)) =>
        const NoteDetailNotFoundState(),
      Failed(:final failure) => NoteDetailErrorState(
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
