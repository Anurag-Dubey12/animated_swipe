import 'package:clock/clock.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/load_status.dart';
import '../../domain/entities/panchang.dart';
import '../../domain/usecases/get_panchang.dart';

class PanchangState extends Equatable {
  const PanchangState({this.status = LoadStatus.initial, required this.date, this.location = const PanchangLocation('New Delhi', 28.6139, 77.2090), this.panchang, this.error});
  final LoadStatus status;
  final DateTime date;
  final PanchangLocation location;
  final Panchang? panchang;
  final String? error;
  @override
  List<Object?> get props => [status, date, location, panchang, error];
}

class PanchangCubit extends Cubit<PanchangState> {
  PanchangCubit(this._getPanchang) : super(PanchangState(date: clock.now()));
  final GetPanchang _getPanchang;

  Future<void> load({DateTime? date, PanchangLocation? location}) async {
    final d = date ?? state.date;
    final loc = location ?? state.location;
    emit(PanchangState(status: LoadStatus.loading, date: d, location: loc, panchang: state.panchang));
    final r = await _getPanchang((date: d, location: loc));
    r.match(
      (f) => emit(PanchangState(status: LoadStatus.failure, date: d, location: loc, error: f.message)),
      (p) => emit(PanchangState(status: LoadStatus.success, date: d, location: loc, panchang: p)),
    );
  }

  Future<void> shiftDays(int days) => load(date: state.date.add(Duration(days: days)));
}
