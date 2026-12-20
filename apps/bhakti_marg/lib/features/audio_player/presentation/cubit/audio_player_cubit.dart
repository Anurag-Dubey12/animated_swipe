import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/audio_track.dart';
import '../../domain/repositories/audio_player_repository.dart';

part 'audio_player_state.dart';

/// Global player behind the mini-player, now-playing screen and lyrics pages.
class AudioPlayerCubit extends Cubit<AudioPlayerState> {
  AudioPlayerCubit(this._repo) : super(const AudioPlayerState()) {
    _sub = _repo.snapshots.listen((s) => emit(state.copyWith(snapshot: s)));
  }

  final AudioPlayerRepository _repo;
  late final StreamSubscription<PlaybackSnapshot> _sub;
  Timer? _sleepTimer;

  Future<void> playTrack(AudioTrack track) async {
    if (state.track?.id == track.id) return toggle();
    emit(state.copyWith(track: track));
    final r = await _repo.load(track);
    r.match((f) => emit(state.copyWith(error: f.message)), (_) {});
  }

  Future<void> toggle() async {
    switch (state.snapshot.status) {
      case PlaybackStatus.playing:
        await _repo.pause();
      case PlaybackStatus.completed:
        await _repo.seek(Duration.zero);
        await _repo.play();
      default:
        await _repo.play();
    }
  }

  Future<void> seek(Duration d) => _repo.seek(d);
  Future<void> seekRelative(Duration delta) {
    final dur = state.snapshot.duration ?? Duration.zero;
    var target = state.snapshot.position + delta;
    if (target < Duration.zero) target = Duration.zero;
    if (dur > Duration.zero && target > dur) target = dur;
    return _repo.seek(target);
  }

  Future<void> toggleLoop() => _repo.setLooping(!state.snapshot.looping);
  Future<void> setSpeed(double s) => _repo.setSpeed(s);

  /// Sleep timer: fades nothing fancy, simply pauses when time is up.
  void setSleepTimer(Duration? d) {
    _sleepTimer?.cancel();
    if (d == null) {
      emit(state.copyWith(clearSleep: true));
      return;
    }
    emit(state.copyWith(sleepRemaining: d));
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      final left = (state.sleepRemaining ?? Duration.zero) - const Duration(seconds: 1);
      if (left <= Duration.zero) {
        t.cancel();
        _repo.pause();
        emit(state.copyWith(clearSleep: true));
      } else {
        emit(state.copyWith(sleepRemaining: left));
      }
    });
  }

  Future<void> stop() async {
    _sleepTimer?.cancel();
    await _repo.stop();
    emit(const AudioPlayerState());
  }

  @override
  Future<void> close() async {
    _sleepTimer?.cancel();
    await _sub.cancel();
    await _repo.dispose();
    return super.close();
  }
}
