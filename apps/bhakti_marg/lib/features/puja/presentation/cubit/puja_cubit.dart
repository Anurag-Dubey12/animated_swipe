import 'package:clock/clock.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/services/ads/ads_service.dart';
import '../../../../core/services/haptics_service.dart';
import '../../../../core/services/sound_effects_service.dart';
import '../../../../core/utils/load_status.dart';
import '../../../deity/domain/entities/deity.dart';
import '../../../deity/domain/usecases/get_deity_by_id.dart';
import '../../domain/entities/puja_offering.dart';
import '../../domain/entities/puja_record.dart';
import '../../domain/usecases/puja_usecases.dart';

class PujaEffect extends Equatable {
  const PujaEffect(this.offering, this.serial);
  final PujaOffering offering;
  /// Unique per trigger so the same offering can be animated repeatedly.
  final int serial;
  @override
  List<Object?> get props => [offering, serial];
}

class PujaState extends Equatable {
  const PujaState({
    this.status = LoadStatus.initial,
    this.deity,
    this.performed = const {},
    this.effect,
    this.startedAt,
    this.completed = false,
    this.aartiActive = false,
  });
  final LoadStatus status;
  final Deity? deity;
  final Set<PujaOffering> performed;
  final PujaEffect? effect;
  final DateTime? startedAt;
  final bool completed;
  final bool aartiActive;

  double get progress => performed.length / PujaOffering.values.length;
  PujaOffering? get nextSuggested => PujaOffering.values.where((o) => !performed.contains(o)).firstOrNull;

  PujaState copyWith({LoadStatus? status, Deity? deity, Set<PujaOffering>? performed, PujaEffect? effect, DateTime? startedAt, bool? completed, bool? aartiActive}) =>
      PujaState(
        status: status ?? this.status,
        deity: deity ?? this.deity,
        performed: performed ?? this.performed,
        effect: effect ?? this.effect,
        startedAt: startedAt ?? this.startedAt,
        completed: completed ?? this.completed,
        aartiActive: aartiActive ?? this.aartiActive,
      );

  @override
  List<Object?> get props => [status, deity, performed, effect, startedAt, completed, aartiActive];
}

/// Drives the virtual mandir: each offering triggers an animation + sound,
/// and completing the sequence records the puja (streaks, stats).
class PujaCubit extends Cubit<PujaState> {
  PujaCubit({
    required GetDeityById getDeity,
    required CompletePuja completePuja,
    required SoundEffectsService sfx,
    required HapticsService haptics,
    required AdsService ads,
  })  : _getDeity = getDeity,
        _complete = completePuja,
        _sfx = sfx,
        _haptics = haptics,
        _ads = ads,
        super(const PujaState());

  final GetDeityById _getDeity;
  final CompletePuja _complete;
  final SoundEffectsService _sfx;
  final HapticsService _haptics;
  final AdsService _ads;
  int _serial = 0;

  Future<void> load(String deityId) async {
    emit(const PujaState(status: LoadStatus.loading));
    final r = await _getDeity(deityId);
    r.match(
      (_) => emit(const PujaState(status: LoadStatus.failure)),
      (d) => emit(PujaState(status: LoadStatus.success, deity: d, startedAt: clock.now())),
    );
  }

  void offer(PujaOffering o) {
    switch (o) {
      case PujaOffering.ghanti:
        _sfx.play(SoundEffect.bell);
        _haptics.medium();
      case PujaOffering.shankh:
        _sfx.play(SoundEffect.shankh);
        _haptics.heavy();
      case PujaOffering.aarti:
        _sfx.play(SoundEffect.bell);
        _haptics.light();
      default:
        _haptics.light();
    }
    emit(state.copyWith(
      performed: {...state.performed, o},
      effect: PujaEffect(o, ++_serial),
      aartiActive: o == PujaOffering.aarti ? true : state.aartiActive,
    ));
  }

  void stopAarti() => emit(state.copyWith(aartiActive: false));

  Future<void> complete() async {
    final d = state.deity;
    if (d == null || state.completed) return;
    final started = state.startedAt ?? clock.now();
    await _complete(PujaRecord(
      id: const Uuid().v4(),
      deityId: d.id,
      offerings: state.performed.toList(),
      performedAt: clock.now(),
      duration: clock.now().difference(started),
    ));
    _sfx.play(SoundEffect.shankh);
    _haptics.heavy();
    emit(state.copyWith(completed: true, aartiActive: false));
  }

  /// Called when the user leaves the completion screen: a natural ad break.
  void onExit() {
    if (state.completed) _ads.onNaturalBreak();
  }
}
