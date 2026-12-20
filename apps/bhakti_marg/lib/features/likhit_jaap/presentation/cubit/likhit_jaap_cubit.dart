import 'package:clock/clock.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/haptics_service.dart';
import '../../../../core/services/sound_effects_service.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_x.dart';
import '../../../sankalp/domain/entities/sankalp.dart';
import '../../../sankalp/domain/usecases/sankalp_usecases.dart';
import '../../domain/entities/likhit_naam.dart';
import '../../domain/usecases/likhit_usecases.dart';

class LikhitJaapState extends Equatable {
  const LikhitJaapState({this.naam = const LikhitNaam('ram', 'राम', 'Ram'), this.stats = const LikhitStats(), this.loaded = false, this.pagesCelebrated = 0});
  final LikhitNaam naam;
  final LikhitStats stats;
  final bool loaded;
  /// Increments whenever a page is completed (drives the celebration).
  final int pagesCelebrated;

  int get total => stats.totalFor(naam.id);
  /// Names already on the current page (0..107).
  int get onPage => total % LikhitNaam.perPage;
  int get pagesForNaam => total ~/ LikhitNaam.perPage;
  int get today => stats.on(dayKey(clock.now()));

  LikhitJaapState copyWith({LikhitNaam? naam, LikhitStats? stats, bool? loaded, int? pagesCelebrated}) => LikhitJaapState(
        naam: naam ?? this.naam,
        stats: stats ?? this.stats,
        loaded: loaded ?? this.loaded,
        pagesCelebrated: pagesCelebrated ?? this.pagesCelebrated,
      );

  @override
  List<Object?> get props => [naam, stats, loaded, pagesCelebrated];
}

class LikhitJaapCubit extends Cubit<LikhitJaapState> {
  LikhitJaapCubit({
    required GetLikhitStats getStats,
    required WriteNaam writeNaam,
    required RecordSankalpProgress recordSankalp,
    required SoundEffectsService sfx,
    required HapticsService haptics,
  })  : _getStats = getStats,
        _write = writeNaam,
        _record = recordSankalp,
        _sfx = sfx,
        _haptics = haptics,
        super(const LikhitJaapState());

  final GetLikhitStats _getStats;
  final WriteNaam _write;
  final RecordSankalpProgress _record;
  final SoundEffectsService _sfx;
  final HapticsService _haptics;
  bool _busy = false;

  Future<void> load({String? naamId}) async {
    final r = await _getStats(const NoParams());
    emit(state.copyWith(stats: r.getOrElse((_) => const LikhitStats()), naam: LikhitNaam.byId(naamId), loaded: true));
  }

  void choose(LikhitNaam n) => emit(state.copyWith(naam: n));

  /// Writes the name once. Serialised so rapid taps never lose a count.
  Future<void> write() async {
    if (_busy) return;
    _busy = true;
    try {
      final now = clock.now();
      final r = await _write(WriteNaamParams(state.naam.id, now));
      final stats = r.toNullable();
      if (stats == null) return;
      final pageDone = stats.totalFor(state.naam.id) % LikhitNaam.perPage == 0;
      emit(state.copyWith(stats: stats, pagesCelebrated: pageDone ? state.pagesCelebrated + 1 : null));
      if (pageDone) {
        _sfx.play(SoundEffect.malaComplete);
        _haptics.heavy();
      } else {
        _haptics.light();
      }
      await _record(SankalpProgress(kind: SankalpKind.likhit, refId: state.naam.id, amount: 1, day: now));
    } finally {
      _busy = false;
    }
  }
}
