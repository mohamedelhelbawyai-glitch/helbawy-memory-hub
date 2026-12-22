import 'package:equatable/equatable.dart';

import 'entry_type.dart';

/// Points at one entry of one type.
final class EntryRef extends Equatable {
  const EntryRef(this.type, this.id);

  final EntryType type;
  final int id;

  @override
  List<Object?> get props => [type, id];
}
