import 'package:equatable/equatable.dart';

import 'entry_type.dart';
import 'search_hit.dart';

/// The hits of one type, shown under one header.
final class EntryGroup extends Equatable {
  const EntryGroup({required this.type, required this.hits});

  final EntryType type;
  final List<SearchHit> hits;

  int get count => hits.length;

  @override
  List<Object?> get props => [type, hits];
}
