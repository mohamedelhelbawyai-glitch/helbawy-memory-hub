part of 'recently_deleted_cubit.dart';

/// What the last Restore or Delete permanently came to.
enum RecentlyDeletedOutcome { none, restored, purged, failed }

sealed class RecentlyDeletedState extends Equatable {
  const RecentlyDeletedState();

  @override
  List<Object?> get props => [];
}

final class RecentlyDeletedInitialState extends RecentlyDeletedState {
  const RecentlyDeletedInitialState();
}

final class RecentlyDeletedLoadingState extends RecentlyDeletedState {
  const RecentlyDeletedLoadingState();
}

/// The deleted entries, newest deleted first. "Nothing deleted" is read from
/// [isEmpty].
final class RecentlyDeletedLoadedState extends RecentlyDeletedState {
  const RecentlyDeletedLoadedState({
    required this.entries,
    required this.now,
    this.hasBanner = false,
    this.outcome = RecentlyDeletedOutcome.none,
    this.outcomeCount = 0,
  });

  final List<DeletedEntry> entries;

  /// When the list was read, for the days left.
  final DateTime now;

  /// "Could not do that" stays until dismissed.
  final bool hasBanner;
  final RecentlyDeletedOutcome outcome;

  /// Grows with every outcome, so the UI can report each one once.
  final int outcomeCount;

  bool get isEmpty => entries.isEmpty;

  int daysLeft(DeletedEntry entry) => entry.daysLeftAt(now);

  RecentlyDeletedLoadedState copyWith({
    List<DeletedEntry>? entries,
    DateTime? now,
    bool? hasBanner,
    RecentlyDeletedOutcome? outcome,
    int? outcomeCount,
  }) => RecentlyDeletedLoadedState(
    entries: entries ?? this.entries,
    now: now ?? this.now,
    hasBanner: hasBanner ?? this.hasBanner,
    outcome: outcome ?? this.outcome,
    outcomeCount: outcomeCount ?? this.outcomeCount,
  );

  @override
  List<Object?> get props => [entries, now, hasBanner, outcome, outcomeCount];
}

final class RecentlyDeletedErrorState extends RecentlyDeletedState {
  const RecentlyDeletedErrorState({
    required this.message,
    this.code,
    this.exception,
    this.stackTrace,
    this.isRetryable = true,
  });

  /// Localization key of the failure; the UI translates it.
  final String message;
  final int? code;
  final Object? exception;
  final StackTrace? stackTrace;
  final bool isRetryable;

  @override
  List<Object?> get props => [message, code, exception, isRetryable];
}
