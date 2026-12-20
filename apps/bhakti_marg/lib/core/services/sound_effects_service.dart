import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

enum SoundEffect {
  bell('audio/bell.wav'),
  shankh('audio/shankh.wav'),
  beadTick('audio/bead_tick.wav'),
  malaComplete('audio/mala_complete.wav');

  const SoundEffect(this.asset);
  final String asset;
}

/// Low-latency one-shot sounds (bell, conch, bead tick). Uses a separate
/// plugin from the music player and mixes with other audio, so a bell can
/// ring over a playing aarti without interrupting it.
class SoundEffectsService {
  final _pools = <SoundEffect, List<AudioPlayer>>{};
  final _cursor = <SoundEffect, int>{};
  bool enabled = true;
  double volume = 0.9;

  static const _poolSize = {SoundEffect.beadTick: 4, SoundEffect.bell: 3};

  Future<void> preload() async {
    try {
      await AudioPlayer.global.setAudioContext(
        AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
      );
      for (final effect in SoundEffect.values) {
        final players = <AudioPlayer>[];
        for (var i = 0; i < (_poolSize[effect] ?? 1); i++) {
          final p = AudioPlayer();
          await p.setReleaseMode(ReleaseMode.stop);
          await p.setPlayerMode(PlayerMode.lowLatency);
          await p.setSource(AssetSource(effect.asset));
          players.add(p);
        }
        _pools[effect] = players;
      }
    } catch (e) {
      debugPrint('SFX preload failed: $e');
    }
  }

  Future<void> play(SoundEffect effect) async {
    if (!enabled) return;
    final pool = _pools[effect];
    if (pool == null || pool.isEmpty) return;
    final i = (_cursor[effect] ?? 0) % pool.length;
    _cursor[effect] = i + 1;
    try {
      final p = pool[i];
      await p.stop();
      await p.play(AssetSource(effect.asset), volume: volume, mode: PlayerMode.lowLatency);
    } catch (e) {
      debugPrint('SFX play failed: $e');
    }
  }

  Future<void> dispose() async {
    for (final pool in _pools.values) {
      for (final p in pool) {
        await p.dispose();
      }
    }
  }
}
