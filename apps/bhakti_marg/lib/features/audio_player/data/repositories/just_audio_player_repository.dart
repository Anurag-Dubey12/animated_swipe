import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/guard.dart';
import '../../../../core/utils/typedefs.dart';
import 'package:fpdart/fpdart.dart' show unit;
import '../../domain/entities/audio_track.dart';
import '../../domain/repositories/audio_player_repository.dart';

/// Music / aarti playback with lock-screen controls (just_audio_background).
class JustAudioPlayerRepository implements AudioPlayerRepository {
  JustAudioPlayerRepository({required this.backgroundEnabled}) {
    _init();
  }

  /// False in tests / when the background plugin failed to initialise.
  final bool backgroundEnabled;
  final _player = AudioPlayer();

  Future<void> _init() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
    } catch (_) {}
  }

  @override
  Stream<PlaybackSnapshot> get snapshots => Rx.combineLatest5(
        _player.playerStateStream,
        _player.positionStream,
        _player.bufferedPositionStream,
        _player.durationStream,
        _player.loopModeStream,
        (PlayerState s, Duration pos, Duration buf, Duration? dur, LoopMode loop) => PlaybackSnapshot(
          status: _map(s),
          position: pos,
          buffered: buf,
          duration: dur,
          looping: loop != LoopMode.off,
          speed: _player.speed,
        ),
      ).distinct();

  static PlaybackStatus _map(PlayerState s) => switch (s.processingState) {
        ProcessingState.idle => PlaybackStatus.idle,
        ProcessingState.loading || ProcessingState.buffering => PlaybackStatus.loading,
        ProcessingState.completed => PlaybackStatus.completed,
        ProcessingState.ready => s.playing ? PlaybackStatus.playing : PlaybackStatus.paused,
      };

  @override
  ResultVoid load(AudioTrack track, {bool autoplay = true}) => guard(() async {
        final tag = MediaItem(id: track.id, title: track.title, album: 'Bhakti Marg', artist: track.subtitle,
            artUri: track.artUrl == null ? null : Uri.tryParse(track.artUrl!));
        final AudioSource source = track.url.startsWith('asset:')
            ? AudioSource.asset(track.url.substring(6), tag: backgroundEnabled ? tag : null)
            : AudioSource.uri(Uri.parse(track.url), tag: backgroundEnabled ? tag : null);
        try {
          await _player.setAudioSource(source);
        } on PlayerException catch (e) {
          throw ServerException(e.message ?? 'Could not load audio');
        }
        await _player.setLoopMode(track.loopByDefault ? LoopMode.one : LoopMode.off);
        if (autoplay) unawaited(_player.play());
        return unit;
      });

  @override
  Future<void> play() => _player.play();
  @override
  Future<void> pause() => _player.pause();
  @override
  Future<void> stop() => _player.stop();
  @override
  Future<void> seek(Duration position) => _player.seek(position);
  @override
  Future<void> setLooping(bool looping) => _player.setLoopMode(looping ? LoopMode.one : LoopMode.off);
  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);
  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);
  @override
  Future<void> dispose() => _player.dispose();
}
