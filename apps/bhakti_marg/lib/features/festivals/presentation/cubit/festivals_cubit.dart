import 'package:clock/clock.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/notification_service.dart';
import '../../../../core/utils/load_status.dart';
import '../../../panchang/domain/entities/panchang.dart';
import '../../../panchang/domain/usecases/get_vrat_days.dart';
import '../../domain/entities/festival.dart';
import '../../domain/usecases/get_upcoming_festivals.dart';

class FestivalsState extends Equatable {
  const FestivalsState({this.status = LoadStatus.initial, this.festivals = const [], this.vratDays = const [], this.error});
  final LoadStatus status;
  final List<Festival> festivals;
  final List<VratDay> vratDays;
  final String? error;
  @override
  List<Object?> get props => [status, festivals, vratDays, error];
}

class FestivalsCubit extends Cubit<FestivalsState> {
  FestivalsCubit({required GetUpcomingFestivals getFestivals, required GetVratDays getVratDays, required NotificationService notifications})
      : _getFestivals = getFestivals,
        _getVratDays = getVratDays,
        _notifications = notifications,
        super(const FestivalsState());

  final GetUpcomingFestivals _getFestivals;
  final GetVratDays _getVratDays;
  final NotificationService _notifications;

  Future<void> load(PanchangLocation location) async {
    emit(const FestivalsState(status: LoadStatus.loading));
    final now = clock.now();
    final fests = await _getFestivals(now);
    final vrats = await _getVratDays((from: now, to: now.add(const Duration(days: 120)), location: location));
    fests.match(
      (f) => emit(FestivalsState(status: LoadStatus.failure, error: f.message)),
      (list) => emit(FestivalsState(status: LoadStatus.success, festivals: list, vratDays: vrats.getOrElse((_) => const []))),
    );
  }

  /// Schedules an evening-before reminder for each upcoming Ekadashi / Purnima
  /// / Amavasya and every festival in the next months.
  Future<void> scheduleVratReminders() async {
    await _notifications.cancelRange(NotificationService.vratBaseId, 40);
    var id = NotificationService.vratBaseId;
    final items = <(DateTime, String, String)>[
      for (final v in state.vratDays.where((v) => v.type == VratType.ekadashi || v.type == VratType.purnima || v.type == VratType.amavasya))
        (v.date, 'Tomorrow is ${v.type.label}', '${v.lunarMonth} ${v.paksha == Paksha.shukla ? 'Shukla' : 'Krishna'} ${v.type.label}. Prepare for your vrat 🙏'),
      for (final f in state.festivals.take(15)) (f.date, 'Tomorrow: ${f.name}', f.description),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    for (final (date, title, body) in items.take(40)) {
      final eve = DateTime(date.year, date.month, date.day).subtract(const Duration(hours: 4)); // 8 PM the day before
      await _notifications.scheduleOnce(id: id++, when: eve, title: title, body: body);
    }
  }
}
