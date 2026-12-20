import 'package:clock/clock.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/utils/date_x.dart';
import '../../../../core/widgets/common.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/festival.dart';

class FestivalCard extends StatelessWidget {
  const FestivalCard({super.key, required this.festival, this.compact = false, this.onTap});
  final Festival festival;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = l.languageCode;
    final days = clock.now().daysUntil(festival.date);
    final when = switch (days) { 0 => l.today, 1 => l.tomorrow, _ => l.inDays(days) };
    final local = festival.localName(lang);
    final emoji = switch (festival.tradition) { 'sikh' => '☬ ', 'jain' => '🙏 ', 'buddhist' => '☸️ ', _ => '' };
    return DivineCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 54,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(color: context.colors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
            child: Column(
              children: [
                Text('${festival.date.day}', style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: context.colors.primary)),
                Text(DateFormat.MMM(lang).format(festival.date).toUpperCase(), maxLines: 1, style: context.text.labelSmall?.copyWith(color: context.colors.primary)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$emoji${festival.name}', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                if (local != festival.name)
                  Text(local, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.script(local, size: 14, color: context.colors.onSurfaceVariant, height: 1.4)),
                const SizedBox(height: 4),
                if (!compact)
                  Text(festival.description, maxLines: 3, overflow: TextOverflow.ellipsis, style: context.text.bodySmall),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: [
                    _pill(context, when, context.colors.primary),
                    if (festival.isTentative) _pill(context, l.tentative, context.colors.outline),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(BuildContext context, String text, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
        child: Text(text, style: context.text.labelSmall?.copyWith(color: c, fontWeight: FontWeight.w600)),
      );
}
