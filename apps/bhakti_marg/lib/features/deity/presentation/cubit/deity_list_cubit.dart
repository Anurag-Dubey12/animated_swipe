import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/load_status.dart';
import '../../domain/entities/deity.dart';
import '../../domain/usecases/get_deities.dart';

/// Top-level filter chips on the deity directory.
enum DeityFilter { all, devi, saintsGurus, hindu, sikh, jain, buddhist }

class DeityListState extends Equatable {
  const DeityListState({
    this.status = LoadStatus.initial,
    this.deities = const [],
    this.query = '',
    this.filter = DeityFilter.all,
    this.regionId,
    this.error,
  });
  final LoadStatus status;
  final List<Deity> deities;
  final String query;
  final DeityFilter filter;
  /// Null shows every region.
  final String? regionId;
  final String? error;

  List<Deity> get visible => deities.where((d) {
        if (!d.matches(query)) return false;
        if (regionId != null && !d.regions.contains(regionId)) return false;
        return switch (filter) {
          DeityFilter.all => true,
          DeityFilter.devi => d.category == DeityCategory.devi,
          DeityFilter.saintsGurus => d.isSaintOrGuru,
          DeityFilter.hindu => d.tradition == DeityTradition.hindu,
          DeityFilter.sikh => d.tradition == DeityTradition.sikh,
          DeityFilter.jain => d.tradition == DeityTradition.jain,
          DeityFilter.buddhist => d.tradition == DeityTradition.buddhist,
        };
      }).toList();

  DeityListState copyWith({
    LoadStatus? status,
    List<Deity>? deities,
    String? query,
    DeityFilter? filter,
    String? Function()? regionId,
    String? error,
  }) =>
      DeityListState(
        status: status ?? this.status,
        deities: deities ?? this.deities,
        query: query ?? this.query,
        filter: filter ?? this.filter,
        regionId: regionId != null ? regionId() : this.regionId,
        error: error,
      );

  @override
  List<Object?> get props => [status, deities, query, filter, regionId, error];
}

class DeityListCubit extends Cubit<DeityListState> {
  DeityListCubit(this._getDeities) : super(const DeityListState());
  final GetDeities _getDeities;

  Future<void> load() async {
    if (state.status == LoadStatus.success) return;
    emit(state.copyWith(status: LoadStatus.loading));
    final r = await _getDeities(const NoParams());
    r.match(
      (f) => emit(state.copyWith(status: LoadStatus.failure, error: f.message)),
      (list) => emit(state.copyWith(status: LoadStatus.success, deities: list)),
    );
  }

  void search(String q) => emit(state.copyWith(query: q));
  void setFilter(DeityFilter f) => emit(state.copyWith(filter: f));
  void setRegion(String? id) => emit(state.copyWith(regionId: () => id));
}
