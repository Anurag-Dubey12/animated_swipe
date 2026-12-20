import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/ads/ads_service.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/utils/date_x.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/divine_background.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../premium/presentation/cubit/premium_cubit.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../cubit/profile_cubit.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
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
                                      ? (auth.user!.cloudSynced ? l.guestCloud : l.guestDevice)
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
                          Expanded(child: Text(l.syncPrompt)),
                          Icon(Icons.chevron_right_rounded, color: context.colors.primary),
                        ],
                      ),
                    ),
                  ],
                  const _PlusCard(),
                  SectionHeader(title: l.yourSadhana),
                  // Rows (not a fixed-ratio grid) so cards grow with long
                  // translations and large text.
                  IntrinsicHeight(
                    child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Expanded(child: _stat(context, '📿', compactCount(s.jaap.totalCount), l.namesChanted)),
                      const SizedBox(width: 10),
                      Expanded(child: _stat(context, '🔥', '${s.jaap.currentStreak} / ${s.jaap.longestStreak}', l.jaapStreakBest)),
                    ]),
                  ),
                  const SizedBox(height: 10),
                  IntrinsicHeight(
                    child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Expanded(child: _stat(context, '🪔', '${s.puja.total}', l.pujasDone)),
                      const SizedBox(width: 10),
                      Expanded(child: _stat(context, '🌺', '${s.puja.currentStreak} / ${s.puja.longestStreak}', l.pujaStreakBest)),
                    ]),
                  ),
                  SectionHeader(title: l.achievements),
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
                  SectionHeader(title: l.more),
                  _link(context, Icons.flag_outlined, l.sankalp, () => context.push(Routes.sankalp)),
                  _link(context, Icons.edit_note_rounded, l.likhitJaap, () => context.push(Routes.likhitJaap)),
                  _link(context, Icons.temple_hindu_outlined, l.tirtha, () => context.push(Routes.tirtha)),
                  _link(context, Icons.favorite_outline_rounded, l.favourites, () => context.push(Routes.favorites)),
                  _link(context, Icons.insights_rounded, l.jaapHistory, () => context.push(Routes.jaapHistory)),
                  _link(context, Icons.event_outlined, l.festivalCalendar, () => context.push(Routes.festivals)),
                  _link(context, Icons.menu_book_outlined, l.pujaVidhi, () => context.push(Routes.pujaGuide)),
                  const _AdFreeTile(),
                  const SizedBox(height: 8),
                  _link(context, Icons.share_rounded, l.shareApp, () => SharePlus.instance.share(ShareParams(text: '🙏 ${AppConstants.appName} — ${AppConstants.appTagline}\n${AppConstants.playStoreUrl}'))),
                  _link(context, Icons.star_rate_rounded, l.rateApp, () => launchUrl(Uri.parse(AppConstants.playStoreUrl), mode: LaunchMode.externalApplication)),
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
                content: Text(earned ? context.l10n.thanksSupport : context.l10n.adUnavailable),
              ));
            },
      child: ListTile(
        leading: const Icon(Icons.spa_outlined),
        title: Text(adFree ? context.l10n.adFreeUntil('${settings.adFreeUntil!.short} ${TimeOfDay.fromDateTime(settings.adFreeUntil!).format(context)}') : context.l10n.adFreeDay),
        subtitle: adFree ? null : Text(context.l10n.watchVideo),
        trailing: adFree ? const Icon(Icons.check_circle_rounded) : const Icon(Icons.play_circle_outline_rounded),
      ),
    );
  }
}

/// Entry to Bhakti Plus; becomes a thank-you badge for members.
class _PlusCard extends StatelessWidget {
  const _PlusCard();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final premium = context.select((PremiumCubit c) => c.state.isPremium);
    const gold = Color(0xFFC9A227);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: DivineCard(
        onTap: () => context.push(Routes.premium),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Color(0xFFF6D365), gold])),
              child: const Text('✨', style: TextStyle(fontSize: 22)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.bhaktiPlus, style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  Text(premium ? l.plusActive : '${l.benefitNoAds} · ${l.benefitSankalp}',
                      maxLines: 2, overflow: TextOverflow.ellipsis, style: context.text.bodySmall),
                ],
              ),
            ),
            Icon(premium ? Icons.verified_rounded : Icons.chevron_right_rounded, color: gold),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 120.ms).slideY(begin: 0.1);
  }
}
