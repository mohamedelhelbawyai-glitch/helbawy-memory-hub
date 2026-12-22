import 'package:equatable/equatable.dart';

import '../../../../core/calendar_date.dart';
import '../../../entry_catalog/domain/entities/entry_ref.dart';

/// An entry in Recently Deleted: kept for [retention], then erased.
final class DeletedEntry extends Equatable {
  const DeletedEntry({
    required this.ref,
    required this.title,
    required this.deletedAt,
  });

  static const retention = Duration(days: 30);

  final EntryRef ref;
  final String title;
  final DateTime deletedAt;

  /// Calendar days before it is erased, at least 1 while it is listed. A
  /// clock set back counts as no time passed (D6, D9).
  int daysLeftAt(DateTime now) {
    final elapsed = daysBetween(dateOnly(deletedAt), dateOnly(now));
    final left = retention.inDays - (elapsed < 0 ? 0 : elapsed);
    return left < 1 ? 1 : left;
  }

  @override
  List<Object?> get props => [ref, title, deletedAt];
}
