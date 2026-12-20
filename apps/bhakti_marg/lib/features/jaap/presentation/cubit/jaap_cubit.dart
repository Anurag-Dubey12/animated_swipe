import 'package:clock/clock.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/ads/ads_service.dart';
import '../../../../core/services/haptics_service.dart';
import '../../../../core/services/home_widget_service.dart';
import '../../../../core/services/sound_effects_service.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/load_status.dart';
import '../../domain/entities/jaap_mantra.dart';
import '../../domain/entities/jaap_session.dart';
import '../../domain/usecases/jaap_usecases.dart';
import '../../../sankalp/domain/entities/sankalp.dart';
import '../../../sankalp/domain/usecases/sankalp_usecases.dart';

part 'jaap_state.dart';

/// The digital japa mala: one tap = one bead, 108 beads = one mala.
class JaapCubit extends Cubit<JaapState> {
  JaapCubit({
    required GetJaapMantras getMantras,
    required SaveJaapSession saveSession,
    required GetJaapStats getStats,
    required SoundEffectsService sfx,
    required HapticsService haptics,
    required AdsService ads,
    required HomeWidgetService homeWidget,
    required RecordSankalpProgress recordSankalp,
  })  : _getMantras = getMantras,
        _save = saveSession,
        _getStats = getStats,
        _sfx = sfx,
        _haptics = haptics,
        _ads = ads,
        _homeWidget = homeWidget,
        _recordSankalp = recordSankalp,
        super(const JaapState());

  final GetJaapMantras _getMantras;
  final SaveJaapSession _save;
  final GetJaapStats _getStats;
  final SoundEffectsService _sfx;
  final HapticsService _haptics;
  final AdsService _ads;
  final HomeWidgetService _homeWidget;
  final RecordSankalpProgress _recordSankalp;

  Future<void> init({String? preferredMantraId, String? deityId, int? defaultTarget}) async {
    if (state.status == LoadStatus.success) {
      if (preferredMantraId != null) selectMantraById(preferredMantraId);
      return;
    }
    emit(state.copyWith(status: LoadStatus.loading));
    final mantras = (await _getMantras(const NoParams())).getOrElse((_) => const []);
    final stats = (await _getStats(const NoParams())).toNullable();
    final chosen = mantras.where((m) => m.id == preferredMantraId).firstOrNull ??
        mantras.where((m) => deityId != null && m.deityId == deityId).firstOrNull ??
        mantras.firstOrNull;
    emit(state.copyWith(
      status: LoadStatus.success,
      mantras: mantras,
      mantra: chosen,
      target: defaultTarget ?? chosen?.defaultTarget ?? AppConstants.defaultJaapTarget,
      todayBefore: stats?.todayCount ?? 0,
    ));
  }

  void selectMantraById(String id) {
    final m = state.mantras.where((m) => m.id == id).firstOrNull;
    if (m != null) selectMantra(m);
  }

  Future<void> selectMantra(JaapMantra m) async {
    if (m.id == state.mantra?.id) return;
    await finishSession();
    emit(state.copyWith(mantra: m));
  }

  void setTarget(int target) => emit(state.copyWith(target: target, targetReached: state.count >= target));

  void increment() {
    final next = state.count + 1;
    final completedMala = next % AppConstants.malaBeads == 0;
    final reached = !state.targetReached && next >= state.target;
    if (completedMala || reached) {
      _sfx.play(SoundEffect.malaComplete);
      _haptics.heavy();
    } else {
      _sfx.play(SoundEffect.beadTick);
      _haptics.tap();
    }
    emit(state.copyWith(
      count: next,
      startedAt: state.startedAt ?? clock.now(),
      malaCelebration: completedMala || reached ? state.malaCelebration + 1 : state.malaCelebration,
      targetReached: state.targetReached || reached,
    ));
  }

  void undo() {
    if (state.count == 0) return;
    _haptics.light();
    final next = state.count - 1;
    emit(state.copyWith(count: next, targetReached: next >= state.target && state.targetReached));
  }

  /// Saves the current session (if any beads were counted) and resets.
  Future<JaapSession?> finishSession() async {
    final m = state.mantra;
    if (state.count == 0 || m == null) return null;
    final started = state.startedAt ?? clock.now();
    final session = JaapSession(
      id: const Uuid().v4(),
      mantraId: m.id,
      mantraText: m.textHi,
      count: state.count,
      target: state.target,
      startedAt: started,
      duration: clock.now().difference(started),
    );
    await _save(session);
    // Counts toward any running jaap sankalp (for this mantra or any mantra).
    await _recordSankalp(SankalpProgress(kind: SankalpKind.jaap, refId: m.id, amount: state.count, day: started));
    final today = state.todayBefore + state.count;
    emit(state.copyWith(count: 0, clearStart: true, targetReached: false, todayBefore: today, lastSaved: session));
    final stats = (await _getStats(const NoParams())).toNullable();
    _homeWidget.updateJaap(todayCount: today, streak: stats?.currentStreak ?? 0, mantra: m.textHi);
    _ads.onNaturalBreak();
    return session;
  }

  void reset() => emit(state.copyWith(count: 0, clearStart: true, targetReached: false));
}
