import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/load_status.dart';
import '../../domain/entities/deity.dart';
import '../../domain/usecases/get_deities.dart';

class DeityListState extends Equatable {
  const DeityListState({this.status = LoadStatus.initial, this.deities = const [], this.query = '', this.error});
  final LoadStatus status;
  final List<Deity> deities;
  final String query;
  final String? error;

  List<Deity> get visible {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return deities;
    return deities
        .where((d) =>
            d.name.toLowerCase().contains(q) ||
            d.nameHi.contains(query.trim()) ||
            d.otherNames.any((n) => n.toLowerCase().contains(q)))
        .toList();
  }

  DeityListState copyWith({LoadStatus? status, List<Deity>? deities, String? query, String? error}) =>
      DeityListState(status: status ?? this.status, deities: deities ?? this.deities, query: query ?? this.query, error: error);

  @override
  List<Object?> get props => [status, deities, query, error];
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
}
