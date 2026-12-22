import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../../../shared/list_query/domain/entities/list_filters.dart';
import '../../../../shared/list_query/domain/entities/list_sort.dart';
import '../../../../shared/list_query/domain/usecases/load_list_sort.dart';
import '../../../../shared/list_query/domain/usecases/save_list_sort.dart';
import '../../domain/entities/certificate.dart';
import '../../domain/entities/certificate_list_query.dart';
import '../../domain/usecases/load_certificates.dart';
import '../../domain/usecases/watch_certificates.dart';

part 'certificates_list_state.dart';

class CertificatesListCubit extends Cubit<CertificatesListState> {
  CertificatesListCubit({
    required this._loadCertificates,
    required this._watchCertificates,
    this._loadSort,
    this._saveSort,
  }) : super(const CertificatesListInitialState());

  final LoadCertificates _loadCertificates;
  final WatchCertificates _watchCertificates;
  final LoadListSort? _loadSort;
  final SaveListSort? _saveSort;
  bool _isSortRestored = false;

  /// Kept here so a search or sort chosen before the first read still applies.
  CertificateListQuery _query = const CertificateListQuery();
  StreamSubscription<void>? _changes;
  int _reads = 0;

  /// Reads the certificates, and again after every change. Also the retry.
  Future<void> load() async {
    await _restoreSort();
    _changes ??= _watchCertificates().listen((_) => _read());
    if (state is! CertificatesListLoadedState) {
      emit(const CertificatesListLoadingState());
    }
    await _read();
  }

  /// Shows the certificates whose title, issuer or tags contain [text].
  void search(String text) => _show(_query.copyWith(search: text));

  /// Takes the filters and sort from the sheet or from a removed chip; keeps
  /// the search.
  void applyFilters(ListFilters filters) =>
      _show(_query.copyWith(filters: filters));

  /// Drops filters and sort; keeps the search.
  void clearFilters() => _show(_query.withoutFilters());

  /// Drops filters, sort and the search.
  void clearAll() => _show(const CertificateListQuery());

  /// The sort the owner chose last time, if this list has not been sorted yet.
  Future<void> _restoreSort() async {
    if (_isSortRestored) return;
    _isSortRestored = true;
    final saved = await _loadSort?.call(ListId.certificates);
    if (saved != null && _query.sort == null) {
      _query = _query.copyWith(filters: _query.filters.withSort(saved));
    }
  }

  void _show(CertificateListQuery query) {
    if (query.sort != _query.sort) {
      unawaited(_saveSort?.call(ListId.certificates, query.sort));
    }
    _query = query;
    final current = state;
    if (current is CertificatesListLoadedState) {
      emit(current.copyWith(query: _query));
    }
  }

  /// What is on screen stays until the new result arrives.
  Future<void> _read() async {
    final read = ++_reads;
    final result = await _loadCertificates();
    if (isClosed || read != _reads) return;
    emit(switch (result) {
      Success(:final value) when value.isEmpty =>
        const CertificatesListEmptyState(),
      Success(:final value) => CertificatesListLoadedState(
        value,
        query: _query,
      ),
      Failed(:final failure) => CertificatesListErrorState(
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
