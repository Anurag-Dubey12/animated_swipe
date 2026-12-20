import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../festivals/domain/entities/festival.dart';
import '../../../festivals/domain/usecases/get_upcoming_festivals.dart';
import '../../../prayer/domain/entities/prayer.dart';
import '../../../prayer/domain/usecases/get_prayers.dart';
import '../../domain/entities/deity.dart';
import '../../domain/usecases/get_deity_by_id.dart';
import '../../../../core/utils/load_status.dart';

class DeityDetailState extends Equatable {
  const DeityDetailState({this.status = LoadStatus.initial, this.deity, this.prayers = const [], this.festivals = const [], this.error});
  final LoadStatus status;
  final Deity? deity;
  final List<Prayer> prayers;
  final List<Festival> festivals;
  final String? error;

  @override
  List<Object?> get props => [status, deity, prayers, festivals, error];
}

class DeityDetailCubit extends Cubit<DeityDetailState> {
  DeityDetailCubit({required GetDeityById getDeity, required GetPrayers getPrayers, required GetUpcomingFestivals getFestivals})
      : _getDeity = getDeity,
        _getPrayers = getPrayers,
        _getFestivals = getFestivals,
        super(const DeityDetailState());

  final GetDeityById _getDeity;
  final GetPrayers _getPrayers;
  final GetUpcomingFestivals _getFestivals;

  Future<void> load(String id) async {
    emit(const DeityDetailState(status: LoadStatus.loading));
    final deity = await _getDeity(id);
    await deity.match(
      (f) async => emit(DeityDetailState(status: LoadStatus.failure, error: f.message)),
      (d) async {
        final prayers = (await _getPrayers(PrayerFilter(deityId: id))).getOrElse((_) => const []);
        final fests = (await _getFestivals(DateTime.now())).getOrElse((_) => const []);
        emit(DeityDetailState(
          status: LoadStatus.success,
          deity: d,
          prayers: prayers,
          festivals: fests.where((f) => f.deityIds.contains(id)).take(3).toList(),
        ));
      },
    );
  }
}
