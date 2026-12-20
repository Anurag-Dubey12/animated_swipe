import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/divine_background.dart';
import '../../../audio_player/presentation/cubit/audio_player_cubit.dart';
import '../../../audio_player/presentation/track_mapper.dart';
import '../../../favorites/domain/entities/favorite.dart';
import '../../../favorites/presentation/widgets/favorite_button.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../domain/entities/prayer.dart';
import '../cubit/prayer_detail_cubit.dart';

class PrayerDetailPage extends StatelessWidget {
  const PrayerDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PrayerDetailCubit, PrayerDetailState>(
      builder: (context, s) {
        final p = s.prayer;
        if (s.status == LoadStatus.failure) return Scaffold(appBar: AppBar(), body: MessageView(title: 'Not found', message: s.error));
        if (p == null) return const Scaffold(body: LoadingView());
        final settings = context.select((SettingsCubit c) => c.state.settings);
        final scale = settings.lyricsScale;
        return Scaffold(
          appBar: AppBar(
            title: Text(p.type.label),
            actions: [
              FavoriteButton(kind: FavoriteKind.prayer, id: p.id),
              IconButton(
                tooltip: 'Share',
                icon: const Icon(Icons.ios_share_rounded),
                onPressed: () => SharePlus.instance.share(ShareParams(text: '${p.titleHi}\n\n${p.lyrics}\n\nShared from ${AppConstants.appName} 🙏')),
              ),
              PopupMenuButton<String>(
                onSelected: (v) {
                  final c = context.read<SettingsCubit>();
                  switch (v) {
                    case 'bigger':
                      c.setLyricsScale(scale + 0.1);
                    case 'smaller':
                      c.setLyricsScale(scale - 0.1);
                    case 'translit':
                      c.setTransliteration(!settings.showTransliteration);
                    case 'copy':
                      Clipboard.setData(ClipboardData(text: p.lyrics));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied')));
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'bigger', child: Text('Larger text')),
                  const PopupMenuItem(value: 'smaller', child: Text('Smaller text')),
                  CheckedPopupMenuItem(value: 'translit', checked: settings.showTransliteration, child: const Text('Show transliteration')),
                  const PopupMenuItem(value: 'copy', child: Text('Copy lyrics')),
                ],
              ),
            ],
          ),
          body: DivineBackground(
            showMandala: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
              children: [
                Text(p.titleHi, textAlign: TextAlign.center, style: AppTypography.script(p.titleHi, size: 30 * scale, color: context.colors.primary, height: 1.3))
                    .animate()
                    .fadeIn()
                    .slideY(begin: 0.2),
                Text(p.title, textAlign: TextAlign.center, style: context.text.titleMedium?.copyWith(color: context.colors.onSurfaceVariant)),
                const SizedBox(height: 12),
                _AudioBar(prayer: p),
                const SizedBox(height: 20),
                DivineCard(
                  padding: const EdgeInsets.all(22),
                  child: SelectableText(
                    p.lyrics,
                    textAlign: TextAlign.center,
                    style: AppTypography.script(p.lyrics, size: 19 * scale, height: 1.9, color: context.colors.onSurface),
                  ),
                ).animate().fadeIn(delay: 150.ms),
                if (settings.showTransliteration && p.transliteration.isNotEmpty) ...[
                  const SectionHeader(title: 'Transliteration'),
                  Text(p.transliteration, style: context.text.bodyLarge?.copyWith(fontStyle: FontStyle.italic, height: 1.6, fontSize: 16 * scale)),
                ],
                if (p.meaning.isNotEmpty) ...[
                  const SectionHeader(title: 'Meaning'),
                  Text(p.meaning, style: context.text.bodyLarge?.copyWith(height: 1.6, fontSize: 15 * scale)),
                ],
                if (s.deity case final d?) ...[
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: () => context.push(Routes.puja(d.id)),
                    icon: const Text('🪔'),
                    label: Text('Perform ${d.name} puja with this ${p.type.label.toLowerCase()}'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AudioBar extends StatelessWidget {
  const _AudioBar({required this.prayer});
  final Prayer prayer;

  @override
  Widget build(BuildContext context) {
    final track = prayer.hasAudio ? prayer.toTrack() : ambientOmTrack;
    return BlocBuilder<AudioPlayerCubit, AudioPlayerState>(
      builder: (context, s) {
        final active = s.track?.id == track.id;
        final playing = active && s.isPlaying;
        return Center(
          child: FilledButton.tonalIcon(
            onPressed: () => context.read<AudioPlayerCubit>().playTrack(track),
            icon: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
            label: Text(prayer.hasAudio
                ? (playing ? 'Pause' : 'Play audio')
                : (playing ? 'Pause Om drone' : 'Recite with Om drone')),
          ),
        );
      },
    );
  }
}
