part of 'audio_player_cubit.dart';

class AudioPlayerState extends Equatable {
  const AudioPlayerState({this.track, this.snapshot = const PlaybackSnapshot(), this.sleepRemaining, this.error});
  final AudioTrack? track;
  final PlaybackSnapshot snapshot;
  final Duration? sleepRemaining;
  final String? error;

  bool get isPlaying => snapshot.status == PlaybackStatus.playing;
  bool get isLoading => snapshot.status == PlaybackStatus.loading;
  bool get hasTrack => track != null;

  double get progress {
    final d = snapshot.duration;
    if (d == null || d.inMilliseconds == 0) return 0;
    return (snapshot.position.inMilliseconds / d.inMilliseconds).clamp(0.0, 1.0);
  }

  AudioPlayerState copyWith({AudioTrack? track, PlaybackSnapshot? snapshot, Duration? sleepRemaining, bool clearSleep = false, String? error, bool clearTrack = false}) =>
      AudioPlayerState(
        track: clearTrack ? null : track ?? this.track,
        snapshot: snapshot ?? this.snapshot,
        sleepRemaining: clearSleep ? null : sleepRemaining ?? this.sleepRemaining,
        error: error,
      );

  @override
  List<Object?> get props => [track, snapshot, sleepRemaining, error];
}
