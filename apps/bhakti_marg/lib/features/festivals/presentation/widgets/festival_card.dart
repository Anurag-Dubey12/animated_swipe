import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/utils/date_x.dart';
import '../../../../core/widgets/common.dart';
import '../../domain/entities/festival.dart';

class FestivalCard extends StatelessWidget {
  const FestivalCard({super.key, required this.festival, this.compact = false, this.onTap});
  final Festival festival;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final days = clock.now().daysUntil(festival.date);
    final when = switch (days) { 0 => 'Today', 1 => 'Tomorrow', _ => 'in $days days' };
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
                Text(_month(festival.date.month), style: context.text.labelSmall?.copyWith(color: context.colors.primary)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(festival.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                Text(festival.nameHi, style: AppTypography.devanagari(size: 14, color: context.colors.onSurfaceVariant, height: 1.4)),
                const SizedBox(height: 4),
                if (!compact)
                  Text(festival.description, maxLines: 3, overflow: TextOverflow.ellipsis, style: context.text.bodySmall),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: [
                    _pill(context, when, context.colors.primary),
                    if (festival.isTentative) _pill(context, 'tentative', context.colors.outline),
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

  static String _month(int m) => const ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'][m - 1];
}
