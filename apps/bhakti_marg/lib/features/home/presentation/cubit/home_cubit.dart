import 'package:clock/clock.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/home_widget_service.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/load_status.dart';
import '../../../deity/domain/entities/deity.dart';
import '../../../deity/domain/usecases/get_deities.dart';
import '../../../deity/domain/usecases/get_deity_of_the_day.dart';
import '../../../festivals/domain/entities/festival.dart';
import '../../../festivals/domain/usecases/get_upcoming_festivals.dart';
import '../../../jaap/domain/entities/jaap_stats.dart';
import '../../../jaap/domain/usecases/jaap_usecases.dart';
import '../../../panchang/domain/entities/panchang.dart';
import '../../../panchang/domain/usecases/get_panchang.dart';
import '../../../puja/domain/entities/puja_record.dart';
import '../../../puja/domain/usecases/puja_usecases.dart';
import '../../domain/entities/daily_verse.dart';
import '../../domain/usecases/get_daily_verse.dart';

class HomeState extends Equatable {
  const HomeState({
    this.status = LoadStatus.initial,
    this.verse,
    this.deityOfDay,
    this.ishta,
    this.featured = const [],
    this.panchang,
    this.nextFestivals = const [],
    this.jaapStats = const JaapStats(),
    this.pujaStats = const PujaStats(),
  });
  final LoadStatus status;
  final DailyVerse? verse;
  final Deity? deityOfDay;
  final Deity? ishta;
  final List<Deity> featured;
  final Panchang? panchang;
  final List<Festival> nextFestivals;
  final JaapStats jaapStats;
  final PujaStats pujaStats;

  @override
  List<Object?> get props => [status, verse, deityOfDay, ishta, featured, panchang, nextFestivals, jaapStats, pujaStats];
}

/// Aggregates the "today" dashboard and refreshes the home-screen widgets.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required GetDailyVerse getVerse,
    required GetDeities getDeities,
    required GetDeityOfTheDay getDeityOfTheDay,
    required GetPanchang getPanchang,
    required GetUpcomingFestivals getFestivals,
    required GetJaapStats getJaapStats,
    required GetPujaStats getPujaStats,
    required HomeWidgetService homeWidget,
  })  : _getVerse = getVerse,
        _getDeities = getDeities,
        _getDeityOfDay = getDeityOfTheDay,
        _getPanchang = getPanchang,
        _getFestivals = getFestivals,
        _getJaapStats = getJaapStats,
        _getPujaStats = getPujaStats,
        _homeWidget = homeWidget,
        super(const HomeState());

  final GetDailyVerse _getVerse;
  final GetDeities _getDeities;
  final GetDeityOfTheDay _getDeityOfDay;
  final GetPanchang _getPanchang;
  final GetUpcomingFestivals _getFestivals;
  final GetJaapStats _getJaapStats;
  final GetPujaStats _getPujaStats;
  final HomeWidgetService _homeWidget;

  Future<void> load({required String? ishtaId, required PanchangLocation location, String languageCode = 'en'}) async {
    if (state.status == LoadStatus.initial) emit(const HomeState(status: LoadStatus.loading));
    final now = clock.now();
    final (verse, deities, deityOfDay, panchang, festivals, jaap, puja) = await (
      _getVerse(now),
      _getDeities(const NoParams()),
      _getDeityOfDay((date: now, ishtaId: ishtaId)),
      _getPanchang((date: now, location: location)),
      _getFestivals(now),
      _getJaapStats(const NoParams()),
      _getPujaStats(const NoParams()),
    ).wait;
    final all = deities.getOrElse((_) => const <Deity>[]);
    final ishta = all.where((d) => d.id == ishtaId).firstOrNull;
    final next = HomeState(
      status: LoadStatus.success,
      verse: verse.toNullable(),
      deityOfDay: deityOfDay.toNullable(),
      ishta: ishta,
      featured: all,
      panchang: panchang.toNullable(),
      nextFestivals: festivals
          .getOrElse((_) => const <Festival>[])
          .where((f) => f.isRelevantFor(languageCode, extraRegions: ishta?.regions ?? const []))
          .take(5)
          .toList(),
      jaapStats: jaap.getOrElse((_) => const JaapStats()),
      pujaStats: puja.getOrElse((_) => const PujaStats()),
    );
    emit(next);
    _pushWidgets(next);
  }

  void _pushWidgets(HomeState s) {
    final deity = s.ishta ?? s.deityOfDay;
    final p = s.panchang;
    _homeWidget.updateDarshan(
      deityName: deity?.nameHi ?? 'ॐ',
      mantra: deity?.mantraHi ?? '',
      verse: s.verse?.translation ?? '',
      verseSource: s.verse?.source ?? '',
      tithi: p == null ? '' : '${p.tithiName} · ${p.pakshaLabel}',
    );
    _homeWidget.updateJaap(todayCount: s.jaapStats.todayCount, streak: s.jaapStats.currentStreak, mantra: deity?.mantraHi ?? 'राम');
  }
}
