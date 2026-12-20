import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/routes.dart';
import '../../../../core/services/ads/ads_service.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/utils/date_x.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/divine_background.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../cubit/profile_cubit.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    final settings = context.watch<SettingsCubit>().state.settings;
    final name = settings.userName.isNotEmpty ? settings.userName : (auth.user?.displayName.isNotEmpty ?? false) ? auth.user!.displayName : 'Bhakt';
    return Scaffold(
      body: DivineBackground(
        child: SafeArea(
          bottom: false,
          child: BlocBuilder<ProfileCubit, ProfileState>(
            builder: (context, s) => RefreshIndicator(
              onRefresh: context.read<ProfileCubit>().load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 34,
                        backgroundColor: context.colors.primary,
                        child: Text(name.characters.first.toUpperCase(), style: const TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: AppTypography.display(size: 26, color: context.colors.onSurface)),
                            Text(
                              auth.user == null
                                  ? '…'
                                  : auth.user!.isGuest
                                      ? (auth.user!.cloudSynced ? 'Guest · backed up anonymously' : 'Guest · saved on this device')
                                      : auth.user!.email ?? '',
                              style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      IconButton(onPressed: () => context.push(Routes.settings), icon: const Icon(Icons.settings_outlined)),
                    ],
                  ).animate().fadeIn(),
                  if (auth.user?.isGuest ?? true) ...[
                    const SizedBox(height: 14),
                    DivineCard(
                      onTap: () => context.push(Routes.login),
                      child: Row(
                        children: [
                          const Icon(Icons.cloud_sync_outlined),
                          const SizedBox(width: 12),
                          const Expanded(child: Text('Create an account to sync your jaap & puja across devices')),
                          Icon(Icons.chevron_right_rounded, color: context.colors.primary),
                        ],
                      ),
                    ),
                  ],
                  const SectionHeader(title: 'Your sadhana'),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.9,
                    children: [
                      _stat(context, '📿', compactCount(s.jaap.totalCount), 'names chanted'),
                      _stat(context, '🔥', '${s.jaap.currentStreak} / ${s.jaap.longestStreak}', 'jaap streak / best'),
                      _stat(context, '🪔', '${s.puja.total}', 'pujas performed'),
                      _stat(context, '🌺', '${s.puja.currentStreak} / ${s.puja.longestStreak}', 'puja streak / best'),
                    ],
                  ),
                  const SectionHeader(title: 'Achievements'),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final (i, a) in s.achievements.indexed)
                        Tooltip(
                          message: a.subtitle,
                          child: Container(
                            width: (MediaQuery.sizeOf(context).width - 70) / 4,
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                            decoration: BoxDecoration(
                              color: a.unlocked ? context.colors.primary.withValues(alpha: 0.12) : context.divine.card,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: a.unlocked ? context.colors.primary : context.divine.cardBorder),
                            ),
                            child: Column(
                              children: [
                                Opacity(opacity: a.unlocked ? 1 : 0.3, child: Text(a.icon, style: const TextStyle(fontSize: 26))),
                                const SizedBox(height: 4),
                                Text(a.title, textAlign: TextAlign.center, maxLines: 2, style: context.text.labelSmall),
                              ],
                            ),
                          ),
                        ).animate(delay: (50 * i).ms).fadeIn().scale(begin: const Offset(0.8, 0.8)),
                    ],
                  ),
                  const SectionHeader(title: 'More'),
                  _link(context, Icons.favorite_outline_rounded, 'Favourites', () => context.push(Routes.favorites)),
                  _link(context, Icons.insights_rounded, 'Jaap history & stats', () => context.push(Routes.jaapHistory)),
                  _link(context, Icons.event_outlined, 'Festivals & vrat calendar', () => context.push(Routes.festivals)),
                  _link(context, Icons.menu_book_outlined, 'Daily puja vidhi', () => context.push(Routes.pujaGuide)),
                  const _AdFreeTile(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _stat(BuildContext context, String e, String v, String l) => DivineCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Text(e, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FittedBox(child: Text(v, style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: context.colors.primary))),
                  Text(l, maxLines: 2, style: context.text.labelSmall),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _link(BuildContext context, IconData icon, String title, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: DivineCard(
          padding: EdgeInsets.zero,
          onTap: onTap,
          child: ListTile(leading: Icon(icon), title: Text(title), trailing: const Icon(Icons.chevron_right_rounded)),
        ),
      );
}

/// Rewarded ad: watch one ad, enjoy 24 hours without banners/interstitials.
class _AdFreeTile extends StatelessWidget {
  const _AdFreeTile();

  @override
  Widget build(BuildContext context) {
    final ads = sl<AdsService>();
    final settings = context.watch<SettingsCubit>().state.settings;
    final adFree = settings.isAdFree(DateTime.now());
    if (!ads.active && !adFree) return const SizedBox.shrink();
    return DivineCard(
      padding: EdgeInsets.zero,
      onTap: adFree
          ? null
          : () async {
              final earned = await ads.showRewarded();
              if (!context.mounted) return;
              if (earned) await context.read<SettingsCubit>().grantAdFreeDay();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(earned ? 'Thank you for supporting the app 🙏 Enjoy a peaceful, ad-free day.' : 'Ad not available right now, please try later.'),
              ));
            },
      child: ListTile(
        leading: const Icon(Icons.spa_outlined),
        title: Text(adFree ? 'Ad-free until ${settings.adFreeUntil!.short} ${TimeOfDay.fromDateTime(settings.adFreeUntil!).format(context)}' : 'Support us: 24 hours ad-free'),
        subtitle: adFree ? null : const Text('Watch one short video'),
        trailing: adFree ? const Icon(Icons.check_circle_rounded) : const Icon(Icons.play_circle_outline_rounded),
      ),
    );
  }
}
