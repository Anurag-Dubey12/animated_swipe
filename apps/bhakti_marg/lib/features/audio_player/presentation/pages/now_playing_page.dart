import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/divine_colors.dart';
import '../../../../core/utils/date_x.dart';
import '../../../../core/widgets/divine_background.dart';
import '../../../../core/widgets/glow_om.dart';
import '../cubit/audio_player_cubit.dart';

class NowPlayingPage extends StatelessWidget {
  const NowPlayingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 32), onPressed: () => context.pop()),
        title: const Text('Now playing'),
        centerTitle: true,
      ),
      body: DivineBackground(
        child: BlocBuilder<AudioPlayerCubit, AudioPlayerState>(
          builder: (context, s) {
            final track = s.track;
            if (track == null) return const Center(child: Text('Nothing is playing'));
            final cubit = context.read<AudioPlayerCubit>();
            final dur = s.snapshot.duration ?? Duration.zero;
            return Padding(
              padding: const EdgeInsets.fromLTRB(28, 8, 28, 32),
              child: Column(
                children: [
                  const Spacer(),
                  _SpinningDisc(playing: s.isPlaying),
                  const Spacer(),
                  Text(track.title, textAlign: TextAlign.center, style: context.text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(track.subtitle, style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant)),
                  const SizedBox(height: 20),
                  Slider(
                    value: dur.inMilliseconds == 0 ? 0 : s.snapshot.position.inMilliseconds.clamp(0, dur.inMilliseconds).toDouble(),
                    max: math.max(1, dur.inMilliseconds).toDouble(),
                    onChanged: (v) => cubit.seek(Duration(milliseconds: v.round())),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [Text(formatDuration(s.snapshot.position)), Text(formatDuration(dur))],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        tooltip: 'Repeat',
                        onPressed: cubit.toggleLoop,
                        icon: Icon(Icons.repeat_one_rounded, color: s.snapshot.looping ? context.colors.primary : null),
                      ),
                      IconButton(iconSize: 34, onPressed: () => cubit.seekRelative(const Duration(seconds: -10)), icon: const Icon(Icons.replay_10_rounded)),
                      FilledButton(
                        style: FilledButton.styleFrom(shape: const CircleBorder(), minimumSize: const Size(76, 76)),
                        onPressed: cubit.toggle,
                        child: s.isLoading
                            ? const SizedBox.square(dimension: 26, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                            : Icon(s.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 40),
                      ),
                      IconButton(iconSize: 34, onPressed: () => cubit.seekRelative(const Duration(seconds: 10)), icon: const Icon(Icons.forward_10_rounded)),
                      _SleepTimerButton(remaining: s.sleepRemaining),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<double>(
                    segments: const [
                      ButtonSegment(value: 0.75, label: Text('0.75×')),
                      ButtonSegment(value: 1.0, label: Text('1×')),
                      ButtonSegment(value: 1.25, label: Text('1.25×')),
                    ],
                    selected: {s.snapshot.speed},
                    onSelectionChanged: (v) => cubit.setSpeed(v.first),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SpinningDisc extends StatefulWidget {
  const _SpinningDisc({required this.playing});
  final bool playing;

  @override
  State<_SpinningDisc> createState() => _SpinningDiscState();
}

class _SpinningDiscState extends State<_SpinningDisc> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 18));

  @override
  void initState() {
    super.initState();
    if (widget.playing) _c.repeat();
  }

  @override
  void didUpdateWidget(covariant _SpinningDisc old) {
    super.didUpdateWidget(old);
    widget.playing ? _c.repeat() : _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: widget.playing ? 1 : 0.92,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutBack,
      child: RotationTransition(
        turns: _c,
        child: Container(
          width: 260,
          height: 260,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [context.divine.glow, context.colors.primary]),
            boxShadow: [BoxShadow(color: context.colors.primary.withValues(alpha: 0.4), blurRadius: 40, spreadRadius: 4)],
          ),
          alignment: Alignment.center,
          child: const GlowOm(size: 200),
        ),
      ),
    );
  }
}

class _SleepTimerButton extends StatelessWidget {
  const _SleepTimerButton({required this.remaining});
  final Duration? remaining;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      tooltip: 'Sleep timer',
      icon: remaining == null
          ? const Icon(Icons.bedtime_outlined)
          : Text(formatDuration(remaining!), style: TextStyle(color: context.colors.primary, fontWeight: FontWeight.w700)),
      onSelected: (m) => context.read<AudioPlayerCubit>().setSleepTimer(m == 0 ? null : Duration(minutes: m)),
      itemBuilder: (_) => [
        for (final m in [5, 15, 30, 60]) PopupMenuItem(value: m, child: Text('Stop after $m min')),
        if (remaining != null) const PopupMenuItem(value: 0, child: Text('Cancel timer')),
      ],
    );
  }
}
