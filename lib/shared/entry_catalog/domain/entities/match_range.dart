import 'package:equatable/equatable.dart';

/// A half-open span `[start, end)` of a shown text that matched.
final class MatchRange extends Equatable {
  const MatchRange(this.start, this.end);

  final int start;
  final int end;

  @override
  List<Object?> get props => [start, end];
}
