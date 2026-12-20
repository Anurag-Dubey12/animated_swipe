import 'package:clock/clock.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/ads/ad_banner.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/utils/date_x.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/deity_avatar.dart';
import '../../../../core/widgets/divine_background.dart';
import '../../../../core/widgets/pressable.dart';
import '../../../deity/domain/entities/deity.dart';
import '../../../festivals/presentation/widgets/festival_card.dart';
import '../../../panchang/domain/entities/panchang.dart';
import '../../../panchang/presentation/widgets/moon_phase.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../cubit/home_cubit.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() {
    final st = context.read<SettingsCubit>().state;
    final s = st.settings;
    return context.read<HomeCubit>().load(ishtaId: s.ishtaDeityId, location: PanchangLocation.byName(s.locationName), languageCode: st.languageCode);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsCubit, SettingsState>(
      listenWhen: (a, b) => a.settings.ishtaDeityId != b.settings.ishtaDeityId || a.settings.locationName != b.settings.locationName || a.languageCode != b.languageCode,
      listener: (_, _) => _load(),
      child: Scaffold(
        body: DivineBackground(
          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (context, s) {
              if (s.status == LoadStatus.loading || s.status == LoadStatus.initial) {
                return const SafeArea(child: _HomeSkeleton());
              }
              return RefreshIndicator(
                onRefresh: _load,
                child: CustomScrollView(
                  slivers: [
                    const SliverToBoxAdapter(child: SafeArea(bottom: false, child: _Header())),
                    if (s.ishta ?? s.deityOfDay case final deity?)
                      SliverToBoxAdapter(child: _DarshanCard(deity: deity, isIshta: s.ishta != null)),
                    const SliverToBoxAdapter(child: _QuickActions()),
                    if (s.panchang case final p?) SliverToBoxAdapter(child: _PanchangStrip(p: p)),
                    SliverToBoxAdapter(child: _SadhanaCard(state: s)),
                    if (s.verse case final v?)
                      SliverToBoxAdapter(
                        child: Column(children: [
                          SectionHeader(title: context.l10n.verseOfTheDay),
                          _VerseCard(source: v.source, sanskrit: v.sanskrit, translation: v.translation),
                        ]),
                      ),
                    if (s.nextFestivals.isNotEmpty) ...[
                      SliverToBoxAdapter(child: SectionHeader(title: context.l10n.upcomingFestivals, action: context.l10n.seeAll, onAction: () => context.push(Routes.festivals))),
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: 150,
                          child: ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            scrollDirection: Axis.horizontal,
                            itemCount: s.nextFestivals.length,
                            separatorBuilder: (_, _) => const SizedBox(width: 12),
                            itemBuilder: (_, i) => SizedBox(width: 240, child: FestivalCard(festival: s.nextFestivals[i], compact: true)),
                          ),
                        ),
                      ),
                    ],
                    SliverToBoxAdapter(child: SectionHeader(title: context.l10n.navDeities, action: context.l10n.seeAll, onAction: () => context.go(Routes.deities))),
                    SliverToBoxAdapter(child: _DeityStrip(deities: s.featured)),
                    const SliverToBoxAdapter(child: AdBanner(padding: EdgeInsets.fromLTRB(0, 20, 0, 8))),
                    const SliverToBoxAdapter(child: SizedBox(height: 24)),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final name = context.select((SettingsCubit c) => c.state.settings.userName);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${switch (greetingFor(clock.now())) { GreetingSlot.morning => context.l10n.goodMorning, GreetingSlot.afternoon => context.l10n.goodAfternoon, GreetingSlot.evening => context.l10n.goodEvening, GreetingSlot.night => context.l10n.goodNight }}${name.isEmpty ? '' : ', $name'} 🙏',
                    style: context.text.titleMedium?.copyWith(color: context.colors.onSurfaceVariant)),
                Text(AppConstants.appName, style: AppTypography.display(size: 30, color: context.colors.primary)),
              ],
            ),
          ),
          IconButton(onPressed: () => context.push(Routes.panchang), icon: const Icon(Icons.calendar_month_outlined), tooltip: 'Panchang'),
          IconButton(onPressed: () => context.push(Routes.settings), icon: const Icon(Icons.tune_rounded), tooltip: 'Settings'),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }
}

class _DarshanCard extends StatelessWidget {
  const _DarshanCard({required this.deity, required this.isIshta});
  final Deity deity;
  final bool isIshta;

  @override
  Widget build(BuildContext context) {
    final primary = Color(deity.primaryColor);
    final secondary = Color(deity.secondaryColor);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Pressable(
        onTap: () => context.push(Routes.deity(deity.id)),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [primary, Color.lerp(primary, secondary, 0.55)!]),
            boxShadow: [BoxShadow(color: primary.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 10))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  DeityAvatar(symbol: deity.symbol, primary: primary, secondary: secondary, imageUrl: deity.imageUrl, size: 76, heroTag: 'deity-${deity.id}-home'),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text((isIshta ? context.l10n.yourIshta : context.l10n.deityOfTheDay).toUpperCase(),
                            style: context.text.labelSmall?.copyWith(color: Colors.white70, letterSpacing: 1.4, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(deity.localName(context.l10n.languageCode), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.script(deity.localName(context.l10n.languageCode), size: 26, color: Colors.white, height: 1.3)),
                        Text(deity.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.85))),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(deity.mantraHi, style: AppTypography.script(deity.mantraHi, size: 18, color: Colors.white, height: 1.4)),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: primary, minimumSize: const Size(0, 46)),
                      onPressed: () => deity.supportsMurtiPuja ? context.push(Routes.puja(deity.id)) : context.go('${Routes.jaap}?deity=${deity.id}'),
                      icon: Text(deity.supportsMurtiPuja ? '🪔' : '🙏'),
                      label: Text(deity.supportsMurtiPuja ? context.l10n.virtualPuja : context.l10n.simran, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white70), minimumSize: const Size(0, 46)),
                      onPressed: () => deity.supportsMurtiPuja ? context.go('${Routes.jaap}?deity=${deity.id}') : context.go(Routes.library),
                      icon: Icon(deity.supportsMurtiPuja ? Icons.blur_circular_rounded : Icons.menu_book_rounded, size: 18),
                      label: Text(deity.supportsMurtiPuja ? context.l10n.naamJaap : context.l10n.gurbani, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.08, curve: Curves.easeOutCubic);
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = [
      ('📿', l.navJaap, () => context.go(Routes.jaap)),
      ('🎯', l.sankalp, () => context.push(Routes.sankalp)),
      ('✍️', l.likhitJaap, () => context.push(Routes.likhitJaap)),
      ('🛕', l.tirtha, () => context.push(Routes.tirtha)),
      ('🌙', l.panchang, () => context.push(Routes.panchang)),
      ('🎉', l.festivals, () => context.push(Routes.festivals)),
      ('🎶', l.aarti, () => context.go(Routes.library)),
      ('📖', l.pujaVidhi, () => context.push(Routes.pujaGuide)),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
      child: Wrap(
        alignment: WrapAlignment.spaceEvenly,
        runSpacing: 12,
        children: [
          for (var i = 0; i < items.length; i++)
            SizedBox(
              width: (MediaQuery.sizeOf(context).width - 24) / 4,
              child: Pressable(
                onTap: items[i].$3,
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: context.divine.card,
                        shape: BoxShape.circle,
                        border: Border.all(color: context.divine.cardBorder),
                        boxShadow: [BoxShadow(color: context.colors.primary.withValues(alpha: 0.08), blurRadius: 12)],
                      ),
                      child: Text(items[i].$1, style: const TextStyle(fontSize: 24)),
                    ),
                    const SizedBox(height: 6),
                    Text(items[i].$2, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: AppTypography.script(items[i].$2, size: 12, weight: FontWeight.w500, height: 1.3)),
                  ],
                ),
              ).animate(delay: (60 * i).ms).fadeIn().scale(begin: const Offset(0.85, 0.85), curve: Curves.easeOutBack),
            ),
        ],
      ),
    );
  }
}

class _PanchangStrip extends StatelessWidget {
  const _PanchangStrip({required this.p});
  final Panchang p;

  @override
  Widget build(BuildContext context) {
    final t = DateFormat.jm();
    final now = clock.now();
    final inRahu = p.rahuKaal.contains(now);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: DivineCard(
        onTap: () => context.push(Routes.panchang),
        child: Column(
          children: [
            Row(
              children: [
                MoonPhase(tithiIndex: p.tithiIndex, size: 46),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${p.tithiName} · ${p.pakshaLabel}', style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      Text('${p.lunarMonth} · ${p.vaar} · ${context.l10n.nakshatra}: ${p.nakshatra}', style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
            const Divider(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _mini(context, '🌅', context.l10n.sunrise, t.format(p.sunrise))),
                Expanded(child: _mini(context, '🌇', context.l10n.sunset, t.format(p.sunset))),
                Expanded(flex: 2, child: _mini(context, inRahu ? '⚠️' : '⏳', context.l10n.rahuKaal, '${t.format(p.rahuKaal.start)}–${t.format(p.rahuKaal.end)}')),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _mini(BuildContext context, String e, String label, String value) => Column(
        children: [
          Text('$e $label', textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.text.labelSmall?.copyWith(color: context.colors.onSurfaceVariant)),
          const SizedBox(height: 2),
          FittedBox(fit: BoxFit.scaleDown, child: Text(value, maxLines: 1, style: context.text.labelLarge?.copyWith(fontWeight: FontWeight.w600))),
        ],
      );
}

class _SadhanaCard extends StatelessWidget {
  const _SadhanaCard({required this.state});
  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final j = state.jaapStats;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          Expanded(child: _stat(context, '🔥', '${j.currentStreak}', context.l10n.dayStreak)),
          const SizedBox(width: 10),
          Expanded(child: _stat(context, '📿', compactCount(j.todayCount), context.l10n.jaapToday)),
          const SizedBox(width: 10),
          Expanded(child: _stat(context, '🪔', '${state.pujaStats.total}', context.l10n.pujas)),
        ],
      ),
    ).animate().fadeIn(delay: 250.ms);
  }

  Widget _stat(BuildContext context, String e, String v, String l) => DivineCard(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            Text(e, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 4),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 700),
              builder: (_, t, _) => Opacity(opacity: t, child: Text(v, style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: context.colors.primary))),
            ),
            Text(l, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.text.labelSmall?.copyWith(color: context.colors.onSurfaceVariant)),
          ],
        ),
      );
}

class _VerseCard extends StatelessWidget {
  const _VerseCard({required this.source, required this.sanskrit, required this.translation});
  final String source;
  final String sanskrit;
  final String translation;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: DivineCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(sanskrit, style: AppTypography.devanagari(size: 18, color: context.colors.primary)),
            const SizedBox(height: 12),
            Text('“$translation”', style: context.text.bodyMedium?.copyWith(height: 1.5, fontStyle: FontStyle.italic)),
            const SizedBox(height: 10),
            Row(
              children: [
                Text('— $source', style: context.text.labelMedium?.copyWith(color: context.colors.onSurfaceVariant)),
                const Spacer(),
                IconButton(
                  tooltip: context.l10n.share,
                  icon: const Icon(Icons.ios_share_rounded, size: 20),
                  onPressed: () => SharePlus.instance.share(ShareParams(text: '$sanskrit\n\n“$translation”\n— $source\n\nShared from ${AppConstants.appName} 🙏')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DeityStrip extends StatelessWidget {
  const _DeityStrip({required this.deities});
  final List<Deity> deities;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 112,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: deities.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, i) {
          final d = deities[i];
          return Pressable(
            onTap: () => context.push(Routes.deity(d.id)),
            child: Column(
              children: [
                DeityAvatar(symbol: d.symbol, primary: Color(d.primaryColor), secondary: Color(d.secondaryColor), imageUrl: d.imageUrl, size: 68),
                const SizedBox(height: 6),
                Text(d.name, style: context.text.labelMedium),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          Skeleton(height: 50, width: 200),
          SizedBox(height: 16),
          Skeleton(height: 210, radius: 28),
          SizedBox(height: 20),
          Skeleton(height: 80),
          SizedBox(height: 16),
          Skeleton(height: 120),
        ],
      );
}
