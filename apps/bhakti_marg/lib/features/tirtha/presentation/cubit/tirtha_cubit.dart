import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/load_status.dart';
import '../../domain/entities/tirtha.dart';
import '../../domain/usecases/tirtha_usecases.dart';

/// Special filters besides circuits.
abstract final class TirthaFilter {
  static const all = 'all';
  static const visited = 'visited';
  static const wishlist = 'wishlist';
}

class TirthaState extends Equatable {
  const TirthaState({
    this.status = LoadStatus.initial,
    this.tirthas = const [],
    this.marks = const TirthaMarks(),
    this.filter = TirthaFilter.all,
    this.query = '',
    this.error,
  });
  final LoadStatus status;
  final List<Tirtha> tirthas;
  final TirthaMarks marks;
  final String filter;
  final String query;
  final String? error;

  List<Tirtha> get visible {
    final q = query.trim().toLowerCase();
    return tirthas.where((t) {
      final okFilter = switch (filter) {
        TirthaFilter.all => true,
        TirthaFilter.visited => marks.visited.contains(t.id),
        TirthaFilter.wishlist => marks.wishlist.contains(t.id),
        final c => t.categories.contains(c),
      };
      if (!okFilter) return false;
      if (q.isEmpty) return true;
      return t.name.toLowerCase().contains(q) || t.nameNative.contains(query.trim()) || t.place.toLowerCase().contains(q) || t.state.toLowerCase().contains(q);
    }).toList();
  }

  int visitedIn(String circuit) => tirthas.where((t) => t.categories.contains(circuit) && marks.visited.contains(t.id)).length;

  TirthaState copyWith({LoadStatus? status, List<Tirtha>? tirthas, TirthaMarks? marks, String? filter, String? query, String? error}) => TirthaState(
        status: status ?? this.status,
        tirthas: tirthas ?? this.tirthas,
        marks: marks ?? this.marks,
        filter: filter ?? this.filter,
        query: query ?? this.query,
        error: error,
      );

  @override
  List<Object?> get props => [status, tirthas, marks, filter, query, error];
}

class TirthaCubit extends Cubit<TirthaState> {
  TirthaCubit({required GetTirthas getTirthas, required GetTirthaMarks getMarks, required ToggleVisited toggleVisited, required ToggleWishlist toggleWishlist})
      : _getTirthas = getTirthas,
        _getMarks = getMarks,
        _toggleVisited = toggleVisited,
        _toggleWishlist = toggleWishlist,
        super(const TirthaState());

  final GetTirthas _getTirthas;
  final GetTirthaMarks _getMarks;
  final ToggleVisited _toggleVisited;
  final ToggleWishlist _toggleWishlist;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    final (t, m) = await (_getTirthas(const NoParams()), _getMarks(const NoParams())).wait;
    t.match(
      (f) => emit(state.copyWith(status: LoadStatus.failure, error: f.message)),
      (list) => emit(state.copyWith(status: LoadStatus.success, tirthas: list, marks: m.getOrElse((_) => const TirthaMarks()))),
    );
  }

  void setFilter(String f) => emit(state.copyWith(filter: f));
  void search(String q) => emit(state.copyWith(query: q));

  /// Returns true when the place is now marked visited.
  Future<bool> toggleVisited(String id) async {
    final r = await _toggleVisited(id);
    r.match((_) {}, (m) => emit(state.copyWith(marks: m)));
    return state.marks.visited.contains(id);
  }

  Future<void> toggleWishlist(String id) async {
    final r = await _toggleWishlist(id);
    r.match((_) {}, (m) => emit(state.copyWith(marks: m)));
  }
}
