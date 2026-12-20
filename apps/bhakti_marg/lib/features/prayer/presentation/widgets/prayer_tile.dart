import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/widgets/pressable.dart';
import '../../../audio_player/presentation/cubit/audio_player_cubit.dart';
import '../../../audio_player/presentation/track_mapper.dart';
import '../../../audio_player/presentation/widgets/equalizer_bars.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/prayer.dart';
import '../l10n/prayer_type_l10n.dart';

class PrayerTile extends StatelessWidget {
  const PrayerTile({super.key, required this.prayer});
  final Prayer prayer;

  static String emojiFor(PrayerType t) => switch (t) {
    PrayerType.aarti => '🪔',
    PrayerType.chalisa => '📜',
    PrayerType.mantra => '🕉️',
    PrayerType.stotra => '🌺',
    PrayerType.bhajan => '🎶',
    PrayerType.gurbani => '☬',
    PrayerType.meditation => '🧘',
  };

  @override
  Widget build(BuildContext context) {
    final playingThis = context.select((AudioPlayerCubit c) => c.state.track?.id == prayer.id && c.state.isPlaying);
    return Pressable(
      scale: 0.98,
      onTap: () => context.push(Routes.prayer(prayer.id)),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.divine.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.divine.cardBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: context.colors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
              child: playingThis
                  ? EqualizerBars(active: true, color: context.colors.primary)
                  : Text(emojiFor(prayer.type), style: const TextStyle(fontSize: 22)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    prayer.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    prayer.titleHi,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.script(prayer.titleHi, size: 14, color: context.colors.onSurfaceVariant, height: 1.4),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(prayer.type.localized(context.l10n), style: context.text.labelSmall?.copyWith(color: context.colors.primary)),
                if (prayer.languageLabel.isNotEmpty)
                  Text(prayer.languageLabel, style: AppTypography.script(prayer.languageLabel, size: 10, color: context.colors.onSurfaceVariant)),
              ],
            ),
            if (prayer.hasAudio)
              IconButton(
                onPressed: () => context.read<AudioPlayerCubit>().playTrack(prayer.toTrack()),
                icon: Icon(playingThis ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded, color: context.colors.primary, size: 32),
              ),
          ],
        ),
      ),
    );
  }
}
