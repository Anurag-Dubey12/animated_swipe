import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../deity/domain/entities/deity.dart';
import '../../../deity/domain/usecases/get_deity_by_id.dart';
import '../../../../core/utils/load_status.dart';
import '../../domain/entities/prayer.dart';
import '../../domain/usecases/get_prayer_by_id.dart';

class PrayerDetailState extends Equatable {
  const PrayerDetailState({this.status = LoadStatus.initial, this.prayer, this.deity, this.error});
  final LoadStatus status;
  final Prayer? prayer;
  final Deity? deity;
  final String? error;
  @override
  List<Object?> get props => [status, prayer, deity, error];
}

class PrayerDetailCubit extends Cubit<PrayerDetailState> {
  PrayerDetailCubit({required GetPrayerById getPrayer, required GetDeityById getDeity})
      : _getPrayer = getPrayer,
        _getDeity = getDeity,
        super(const PrayerDetailState());

  final GetPrayerById _getPrayer;
  final GetDeityById _getDeity;

  Future<void> load(String id) async {
    emit(const PrayerDetailState(status: LoadStatus.loading));
    final r = await _getPrayer(id);
    await r.match(
      (f) async => emit(PrayerDetailState(status: LoadStatus.failure, error: f.message)),
      (p) async {
        final deity = p.deityIds.isEmpty ? null : (await _getDeity(p.deityIds.first)).toNullable();
        emit(PrayerDetailState(status: LoadStatus.success, prayer: p, deity: deity));
      },
    );
  }
}
