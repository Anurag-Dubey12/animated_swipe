import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/widgets/deity_avatar.dart';
import '../../../../core/widgets/pressable.dart';
import '../../domain/entities/deity.dart';

class DeityCard extends StatelessWidget {
  const DeityCard({super.key, required this.deity});
  final Deity deity;

  @override
  Widget build(BuildContext context) {
    final primary = Color(deity.primaryColor);
    final secondary = Color(deity.secondaryColor);
    return Pressable(
      onTap: () => context.push(Routes.deity(deity.id)),
      child: Container(
        decoration: BoxDecoration(
          color: context.divine.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: context.divine.cardBorder),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [primary.withValues(alpha: context.isDark ? 0.25 : 0.12), context.divine.card],
          ),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            DeityAvatar(symbol: deity.symbol, primary: primary, secondary: secondary, imageUrl: deity.imageUrl, size: 82, heroTag: 'deity-${deity.id}'),
            const SizedBox(height: 12),
            Text(deity.name, style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            Text(deity.nameHi, style: AppTypography.devanagari(size: 14, color: context.colors.onSurfaceVariant, height: 1.4)),
            const SizedBox(height: 4),
            Text(deity.title.split('·').first.trim(), maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.labelSmall?.copyWith(color: primary)),
          ],
        ),
      ),
    );
  }
}
