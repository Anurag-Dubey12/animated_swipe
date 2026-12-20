import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/load_status.dart';
import '../../domain/entities/prayer.dart';
import '../../domain/usecases/get_prayers.dart';

class LibraryState extends Equatable {
  const LibraryState({this.status = LoadStatus.initial, this.prayers = const [], this.filter, this.query = '', this.error});
  final LoadStatus status;
  final List<Prayer> prayers;
  final PrayerType? filter;
  final String query;
  final String? error;

  List<Prayer> get visible {
    final q = query.trim().toLowerCase();
    return prayers
        .where((p) => filter == null || p.type == filter)
        .where((p) => q.isEmpty || p.title.toLowerCase().contains(q) || p.titleHi.contains(query.trim()) || p.lyrics.contains(query.trim()))
        .toList();
  }

  LibraryState copyWith({LoadStatus? status, List<Prayer>? prayers, PrayerType? filter, bool clearFilter = false, String? query, String? error}) =>
      LibraryState(
        status: status ?? this.status,
        prayers: prayers ?? this.prayers,
        filter: clearFilter ? null : filter ?? this.filter,
        query: query ?? this.query,
        error: error,
      );

  @override
  List<Object?> get props => [status, prayers, filter, query, error];
}

class LibraryCubit extends Cubit<LibraryState> {
  LibraryCubit(this._getPrayers) : super(const LibraryState());
  final GetPrayers _getPrayers;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    final r = await _getPrayers(const PrayerFilter());
    r.match(
      (f) => emit(state.copyWith(status: LoadStatus.failure, error: f.message)),
      (list) => emit(state.copyWith(status: LoadStatus.success, prayers: list)),
    );
  }

  void setFilter(PrayerType? type) => emit(type == null ? state.copyWith(clearFilter: true) : state.copyWith(filter: type));
  void search(String q) => emit(state.copyWith(query: q));
}
