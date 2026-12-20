import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/deity_avatar.dart';
import '../../../../core/widgets/divine_background.dart';
import '../../../favorites/domain/entities/favorite.dart';
import '../../../favorites/presentation/widgets/favorite_button.dart';
import '../../../festivals/presentation/widgets/festival_card.dart';
import '../../../prayer/presentation/widgets/prayer_tile.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../cubit/deity_detail_cubit.dart';

class DeityDetailPage extends StatelessWidget {
  const DeityDetailPage({super.key});

  /// Localised weekday name; 2024-01-01 was a Monday.
  static String _day(int weekday, String lang) => DateFormat.EEEE(lang).format(DateTime(2024, 1, weekday));

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeityDetailCubit, DeityDetailState>(
      builder: (context, s) {
        final d = s.deity;
        if (s.status == LoadStatus.failure) return Scaffold(appBar: AppBar(), body: MessageView(title: 'Not found', message: s.error));
        if (d == null) return const Scaffold(body: LoadingView());
        final primary = Color(d.primaryColor);
        final secondary = Color(d.secondaryColor);
        final isIshta = context.select((SettingsCubit c) => c.state.settings.ishtaDeityId == d.id);
        final l = context.l10n;
        final lang = l.languageCode;
        final localName = d.localName(lang);
        return Scaffold(
          body: DivineBackground(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 320,
                  pinned: true,
                  stretch: true,
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  actions: [FavoriteButton(kind: FavoriteKind.deity, id: d.id, color: Colors.white)],
                  flexibleSpace: FlexibleSpaceBar(
                    stretchModes: const [StretchMode.zoomBackground, StretchMode.fadeTitle],
                    title: Text(localName, style: AppTypography.script(localName, size: 18, color: Colors.white, weight: FontWeight.w700)),
                    background: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [primary, Color.lerp(primary, secondary, 0.6)!]),
                      ),
                      child: SafeArea(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            DeityAvatar(symbol: d.symbol, primary: primary, secondary: secondary, imageUrl: d.imageUrl, size: 140, heroTag: 'deity-${d.id}'),
                            const SizedBox(height: 14),
                            Text(d.secondaryName(lang), style: AppTypography.script(d.secondaryName(lang), size: 26, color: Colors.white, height: 1.3)),
                            Text(d.title, style: const TextStyle(color: Colors.white70)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: d.supportsMurtiPuja
                              ? FilledButton.icon(
                                  style: FilledButton.styleFrom(backgroundColor: primary),
                                  onPressed: () => context.push(Routes.puja(d.id)),
                                  icon: const Text('🪔'),
                                  label: Text(l.virtualPuja),
                                )
                              : FilledButton.icon(
                                  style: FilledButton.styleFrom(backgroundColor: primary),
                                  onPressed: () => context.go('${Routes.jaap}?deity=${d.id}'),
                                  icon: const Text('🙏'),
                                  label: Text(l.simran),
                                ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: d.supportsMurtiPuja
                              ? OutlinedButton.icon(
                                  onPressed: () => context.go('${Routes.jaap}?deity=${d.id}'),
                                  icon: const Icon(Icons.blur_circular_rounded),
                                  label: Text(l.naamJaap),
                                )
                              : OutlinedButton.icon(
                                  onPressed: () => context.push(Routes.library),
                                  icon: const Icon(Icons.menu_book_rounded),
                                  label: Text(l.gurbani),
                                ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn().slideY(begin: 0.2),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: DivineCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.mantra, style: context.text.labelMedium?.copyWith(color: context.colors.onSurfaceVariant)),
                          const SizedBox(height: 6),
                          Text(d.mantraHi, style: AppTypography.script(d.mantraHi, size: 22, color: primary, height: 1.6)),
                          Text(d.mantra, style: context.text.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
                          const Divider(height: 28),
                          Text(d.description, style: context.text.bodyMedium?.copyWith(height: 1.6)),
                          const SizedBox(height: 14),
                          Text(l.otherNames, style: context.text.labelMedium?.copyWith(color: context.colors.onSurfaceVariant)),
                          const SizedBox(height: 6),
                          Wrap(spacing: 6, runSpacing: 6, children: [
                            for (final n in {...d.names.values.where((n) => n != localName), ...d.otherNames}.take(10))
                              Chip(label: Text(n, style: AppTypography.script(n, size: 13)), visualDensity: VisualDensity.compact),
                          ]),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Row(
                      children: [
                        if (d.weekdays.isNotEmpty) ...[
                          Expanded(
                            child: _InfoTile(icon: '📅', title: l.specialDays, value: d.weekdays.map((w) => _day(w, lang)).join(', ')),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(child: _InfoTile(icon: '🌸', title: l.offerings, value: d.offerings.take(3).join(', '))),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: isIshta
                        ? Row(children: [const Icon(Icons.verified_rounded, size: 18), const SizedBox(width: 6), Flexible(child: Text(l.yourIshta, style: context.text.labelMedium))])
                        : TextButton.icon(
                            onPressed: () => context.read<SettingsCubit>().setIshtaDeity(d.id),
                            icon: const Icon(Icons.palette_outlined),
                            label: Text(l.makeIshta),
                          ),
                  ),
                ),
                if (s.prayers.isNotEmpty) ...[
                  SliverToBoxAdapter(child: SectionHeader(title: l.prayersFor)),
                  SliverList.separated(
                    itemCount: s.prayers.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: PrayerTile(prayer: s.prayers[i])),
                  ),
                ],
                if (s.festivals.isNotEmpty) ...[
                  SliverToBoxAdapter(child: SectionHeader(title: l.upcomingFestivals)),
                  SliverList.separated(
                    itemCount: s.festivals.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: FestivalCard(festival: s.festivals[i])),
                  ),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 40)),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.icon, required this.title, required this.value});
  final String icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => DivineCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$icon  $title', style: context.text.labelSmall?.copyWith(color: context.colors.onSurfaceVariant)),
            const SizedBox(height: 4),
            Text(value, style: context.text.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
          ],
        ),
      );
}
