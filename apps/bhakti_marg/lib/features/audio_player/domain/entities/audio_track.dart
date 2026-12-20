import 'package:equatable/equatable.dart';

class AudioTrack extends Equatable {
  const AudioTrack({required this.id, required this.title, required this.subtitle, required this.url, this.artUrl, this.loopByDefault = false});
  final String id;
  final String title;
  final String subtitle;
  /// `https://...` or `asset:assets/...`.
  final String url;
  final String? artUrl;
  /// Ambient drones loop forever; aartis play once.
  final bool loopByDefault;

  @override
  List<Object?> get props => [id, title, subtitle, url, artUrl, loopByDefault];
}

enum PlaybackStatus { idle, loading, playing, paused, completed, error }

class PlaybackSnapshot extends Equatable {
  const PlaybackSnapshot({
    this.status = PlaybackStatus.idle,
    this.position = Duration.zero,
    this.buffered = Duration.zero,
    this.duration,
    this.looping = false,
    this.speed = 1.0,
  });
  final PlaybackStatus status;
  final Duration position;
  final Duration buffered;
  final Duration? duration;
  final bool looping;
  final double speed;

  @override
  List<Object?> get props => [status, position, buffered, duration, looping, speed];
}
