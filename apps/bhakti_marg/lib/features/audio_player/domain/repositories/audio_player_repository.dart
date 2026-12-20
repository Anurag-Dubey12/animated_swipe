import '../../../../core/utils/typedefs.dart';
import '../entities/audio_track.dart';

abstract interface class AudioPlayerRepository {
  Stream<PlaybackSnapshot> get snapshots;
  ResultVoid load(AudioTrack track, {bool autoplay = true});
  Future<void> play();
  Future<void> pause();
  Future<void> stop();
  Future<void> seek(Duration position);
  Future<void> setLooping(bool looping);
  Future<void> setSpeed(double speed);
  Future<void> setVolume(double volume);
  Future<void> dispose();
}
