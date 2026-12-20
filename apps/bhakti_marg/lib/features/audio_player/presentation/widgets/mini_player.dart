import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/theme/divine_colors.dart';
import '../cubit/audio_player_cubit.dart';
import 'equalizer_bars.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AudioPlayerCubit, AudioPlayerState>(
      builder: (context, s) {
        final track = s.track;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, a) => SizeTransition(sizeFactor: a, alignment: Alignment.bottomCenter, child: FadeTransition(opacity: a, child: child)),
          child: track == null
              ? const SizedBox(width: double.infinity)
              : GestureDetector(
                  key: const ValueKey('mini'),
                  onTap: () => context.push(Routes.nowPlaying),
                  onVerticalDragEnd: (d) {
                    if ((d.primaryVelocity ?? 0) < -200) context.push(Routes.nowPlaying);
                  },
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    decoration: BoxDecoration(
                      color: context.divine.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: context.divine.cardBorder),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 16, offset: const Offset(0, 6))],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(color: context.colors.primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                                child: EqualizerBars(active: s.isPlaying, color: context.colors.primary),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                                    Text(track.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant)),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: context.read<AudioPlayerCubit>().toggle,
                                icon: s.isLoading
                                    ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                                    : Icon(s.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
                              ),
                              IconButton(onPressed: context.read<AudioPlayerCubit>().stop, icon: const Icon(Icons.close_rounded)),
                            ],
                          ),
                        ),
                        LinearProgressIndicator(value: s.progress, minHeight: 2, backgroundColor: Colors.transparent),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}
