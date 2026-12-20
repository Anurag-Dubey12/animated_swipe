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
import '../../../../core/widgets/flower_shower.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../audio_player/presentation/cubit/audio_player_cubit.dart';
import '../../../audio_player/presentation/track_mapper.dart';
import '../../../favorites/domain/entities/favorite.dart';
import '../../../favorites/presentation/widgets/favorite_button.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../domain/entities/prayer.dart';
import '../l10n/prayer_type_l10n.dart';
import '../cubit/prayer_detail_cubit.dart';

class PrayerDetailPage extends StatelessWidget {
  const PrayerDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PrayerDetailCubit, PrayerDetailState>(
      builder: (context, s) {
        final l = context.l10n;
        final p = s.prayer;
        if (s.status == LoadStatus.failure) {
          return Scaffold(
            appBar: AppBar(),
            body: MessageView(title: l.notFound, message: s.error),
          );
        }
        if (p == null) return const Scaffold(body: LoadingView());
        final settings = context.select((SettingsCubit c) => c.state.settings);
        final scale = settings.lyricsScale;
        return Scaffold(
          appBar: AppBar(
            title: Text(p.type.localized(l)),
            actions: [
              FavoriteButton(kind: FavoriteKind.prayer, id: p.id),
              IconButton(
                tooltip: l.share,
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
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.copied)));
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'bigger', child: Text(l.largerText)),
                  PopupMenuItem(value: 'smaller', child: Text(l.smallerText)),
                  CheckedPopupMenuItem(value: 'translit', checked: settings.showTransliteration, child: Text(l.transliteration)),
                  PopupMenuItem(value: 'copy', child: Text(l.copyText)),
                ],
              ),
            ],
          ),
          body: Stack(
            children: [
              DivineBackground(
                showMandala: false,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                  children: [
                    Text(
                      p.titleHi,
                      textAlign: TextAlign.center,
                      style: AppTypography.script(p.titleHi, size: 30 * scale, color: context.colors.primary, height: 1.3),
                    ).animate().fadeIn().slideY(begin: 0.2),
                    Text(
                      p.title,
                      textAlign: TextAlign.center,
                      style: context.text.titleMedium?.copyWith(color: context.colors.onSurfaceVariant),
                    ),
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
                    const SizedBox(height: 16),
                    Center(
                      child: FilledButton.icon(
                        onPressed: context.read<PrayerDetailCubit>().markRecited,
                        icon: const Icon(Icons.check_circle_outline_rounded),
                        label: Text(l.markRecited),
                      ),
                    ),
                    if (s.recitedToday > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          '🙏 ${l.recitedTimes(s.recitedToday)}',
                          textAlign: TextAlign.center,
                          style: context.text.labelLarge?.copyWith(color: context.colors.primary),
                        ).animate(key: ValueKey(s.recitedToday)).scale(begin: const Offset(0.9, 0.9)).fadeIn(),
                      ),
                    if (settings.showTransliteration && p.transliteration.isNotEmpty) ...[
                      SectionHeader(title: l.transliteration),
                      Text(
                        p.transliteration,
                        style: context.text.bodyLarge?.copyWith(fontStyle: FontStyle.italic, height: 1.6, fontSize: 16 * scale),
                      ),
                    ],
                    if (p.meaning.isNotEmpty) ...[
                      SectionHeader(title: l.meaning),
                      Text(p.meaning, style: context.text.bodyLarge?.copyWith(height: 1.6, fontSize: 15 * scale)),
                    ],
                    if (s.deity case final d?) ...[
                      const SizedBox(height: 24),
                      OutlinedButton.icon(
                        onPressed: () => context.push(Routes.puja(d.id)),
                        icon: const Text('🪔'),
                        label: Text('${l.performPuja} · ${d.localName(l.languageCode)}'),
                      ),
                    ],
                  ],
                ),
              ),
              IgnorePointer(child: FlowerShower(trigger: s.sankalpFulfilled)),
            ],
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
            label: Text(playing ? context.l10n.pause : (prayer.hasAudio ? context.l10n.playAudio : context.l10n.reciteWithOm)),
          ),
        );
      },
    );
  }
}
