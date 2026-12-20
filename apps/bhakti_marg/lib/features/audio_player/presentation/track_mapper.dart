import '../../prayer/domain/entities/prayer.dart';
import '../domain/entities/audio_track.dart';

extension PrayerToTrack on Prayer {
  AudioTrack toTrack() => AudioTrack(
        id: id,
        title: title,
        subtitle: '$titleHi · ${type.label}',
        url: audioUrl,
        loopByDefault: type == PrayerType.meditation,
      );
}

/// Ambient bed offered on lyrics pages that have no recording yet.
const ambientOmTrack = AudioTrack(
  id: 'ambient-om',
  title: 'Om Meditation Drone',
  subtitle: 'ॐ · Ambient',
  url: 'asset:assets/audio/om_drone.wav',
  loopByDefault: true,
);
