import 'package:clock/clock.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/haptics_service.dart';
import '../../../../core/services/sound_effects_service.dart';
import '../../../../core/utils/load_status.dart';
import '../../../deity/domain/entities/deity.dart';
import '../../../deity/domain/usecases/get_deity_by_id.dart';
import '../../../sankalp/domain/entities/sankalp.dart';
import '../../../sankalp/domain/usecases/sankalp_usecases.dart';
import '../../domain/entities/prayer.dart';
import '../../domain/usecases/get_prayer_by_id.dart';
import '../../domain/usecases/record_paath.dart';

class PrayerDetailState extends Equatable {
  const PrayerDetailState({this.status = LoadStatus.initial, this.prayer, this.deity, this.error, this.recitedToday = 0, this.sankalpFulfilled = 0});
  final LoadStatus status;
  final Prayer? prayer;
  final Deity? deity;
  final String? error;
  final int recitedToday;

  /// Bumped when a recitation completes a sankalp, to trigger a celebration.
  final int sankalpFulfilled;

  PrayerDetailState copyWith({int? recitedToday, int? sankalpFulfilled}) => PrayerDetailState(
    status: status,
    prayer: prayer,
    deity: deity,
    error: error,
    recitedToday: recitedToday ?? this.recitedToday,
    sankalpFulfilled: sankalpFulfilled ?? this.sankalpFulfilled,
  );

  @override
  List<Object?> get props => [status, prayer, deity, error, recitedToday, sankalpFulfilled];
}

class PrayerDetailCubit extends Cubit<PrayerDetailState> {
  PrayerDetailCubit({
    required GetPrayerById getPrayer,
    required GetDeityById getDeity,
    required GetPaathCount getPaathCount,
    required RecordPaath recordPaath,
    required RecordSankalpProgress recordSankalp,
    required SoundEffectsService sfx,
    required HapticsService haptics,
  }) : _getPrayer = getPrayer,
       _getDeity = getDeity,
       _getPaathCount = getPaathCount,
       _recordPaath = recordPaath,
       _recordSankalp = recordSankalp,
       _sfx = sfx,
       _haptics = haptics,
       super(const PrayerDetailState());

  final GetPrayerById _getPrayer;
  final GetDeityById _getDeity;
  final GetPaathCount _getPaathCount;
  final RecordPaath _recordPaath;
  final RecordSankalpProgress _recordSankalp;
  final SoundEffectsService _sfx;
  final HapticsService _haptics;

  Future<void> load(String id) async {
    emit(const PrayerDetailState(status: LoadStatus.loading));
    final r = await _getPrayer(id);
    await r.match((f) async => emit(PrayerDetailState(status: LoadStatus.failure, error: f.message)), (p) async {
      final deity = p.deityIds.isEmpty ? null : (await _getDeity(p.deityIds.first)).toNullable();
      final count = (await _getPaathCount(PaathParams(p.id, clock.now()))).getOrElse((_) => 0);
      emit(PrayerDetailState(status: LoadStatus.success, prayer: p, deity: deity, recitedToday: count));
    });
  }

  /// One full recitation: counted for today and toward any paath sankalp.
  Future<void> markRecited() async {
    final p = state.prayer;
    if (p == null) return;
    final now = clock.now();
    final count = (await _recordPaath(PaathParams(p.id, now))).getOrElse((_) => state.recitedToday + 1);
    // The repository returns only the sankalps this recitation just completed.
    final completed = (await _recordSankalp(SankalpProgress(kind: SankalpKind.paath, refId: p.id, amount: 1, day: now))).getOrElse((_) => const []);
    final fulfilled = completed.isNotEmpty;
    _sfx.play(fulfilled ? SoundEffect.shankh : SoundEffect.bell);
    fulfilled ? _haptics.heavy() : _haptics.tap();
    emit(state.copyWith(recitedToday: count, sankalpFulfilled: fulfilled ? state.sankalpFulfilled + 1 : null));
  }
}
