import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/animated_diya.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/deity_avatar.dart';
import '../../../../core/widgets/flower_shower.dart';
import '../../../../core/widgets/pressable.dart';
import '../../domain/entities/puja_offering.dart';
import '../../../../l10n/app_localizations.dart';
import '../l10n/puja_offering_l10n.dart';
import '../cubit/puja_cubit.dart';
import '../widgets/mandir_effects.dart';

class PujaPage extends StatelessWidget {
  const PujaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PujaCubit, PujaState>(
      builder: (context, s) {
        final d = s.deity;
        if (s.status == LoadStatus.failure) return Scaffold(appBar: AppBar(), body: const MessageView(title: 'Deity not found'));
        if (d == null) return const Scaffold(backgroundColor: Color(0xFF1A0F0A), body: LoadingView());
        final primary = Color(d.primaryColor);
        final secondary = Color(d.secondaryColor);
        int serialOf(PujaOffering o) => s.effect?.offering == o ? s.effect!.serial : 0;
        return PopScope(
          onPopInvokedWithResult: (_, _) => context.read<PujaCubit>().onExit(),
          child: Scaffold(
            backgroundColor: const Color(0xFF1A0F0A),
            extendBodyBehindAppBar: true,
            appBar: AppBar(
              foregroundColor: Colors.white,
              title: Text('${d.name} Puja'),
              actions: [
                IconButton(tooltip: 'Puja vidhi', onPressed: () => context.push(Routes.pujaGuide), icon: const Icon(Icons.menu_book_rounded)),
              ],
            ),
            body: Stack(
              children: [
                // Sanctum
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0, -0.25),
                        radius: 1.1,
                        colors: [Color.lerp(primary, const Color(0xFF1A0F0A), 0.45)!, const Color(0xFF1A0F0A)],
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: SafeArea(
                    child: Column(
                      children: [
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, c) {
                              final avatar = (c.maxWidth * 0.5).clamp(140.0, 240.0);
                              return Stack(
                                alignment: Alignment.center,
                                children: [
                                  Positioned.fill(child: CustomPaint(painter: MandirArchPainter(color: primary, gold: context.divine.gold))),
                                  Positioned(top: c.maxHeight * 0.13, left: c.maxWidth * 0.2, child: SwingingBell(trigger: serialOf(PujaOffering.ghanti))),
                                  Positioned(top: c.maxHeight * 0.13, right: c.maxWidth * 0.2, child: SwingingBell(trigger: serialOf(PujaOffering.ghanti) + serialOf(PujaOffering.aarti))),
                                  RippleBurst(trigger: serialOf(PujaOffering.shankh), color: Colors.white, rings: 4, size: avatar * 2),
                                  RippleBurst(trigger: serialOf(PujaOffering.jal), color: const Color(0xFF64B5F6), rings: 3, size: avatar * 1.5),
                                  // Halo + deity
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 900),
                                    width: avatar * 1.35,
                                    height: avatar * 1.35,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: secondary.withValues(alpha: 0.25 + 0.4 * s.progress),
                                          blurRadius: 40 + 40 * s.progress,
                                          spreadRadius: 4 + 10 * s.progress,
                                        ),
                                      ],
                                    ),
                                  ),
                                  DeityAvatar(symbol: d.symbol, primary: primary, secondary: secondary, imageUrl: d.imageUrl, size: avatar, heroTag: 'deity-${d.id}'),
                                  if (s.performed.contains(PujaOffering.tilak))
                                    Positioned(
                                      top: c.maxHeight / 2 - avatar * 0.34,
                                      child: Container(width: 10, height: 18, decoration: BoxDecoration(color: const Color(0xFFD50000), borderRadius: BorderRadius.circular(6)))
                                          .animate()
                                          .scale(duration: 500.ms, curve: Curves.easeOutBack),
                                    ),
                                  if (s.performed.contains(PujaOffering.deep)) ...[
                                    Positioned(bottom: 18, left: c.maxWidth * 0.12, child: const AnimatedDiya(size: 54).animate().fadeIn(duration: 600.ms).scale()),
                                    Positioned(bottom: 18, right: c.maxWidth * 0.12, child: const AnimatedDiya(size: 54).animate().fadeIn(duration: 600.ms, delay: 150.ms).scale()),
                                  ],
                                  Positioned(bottom: 10, left: c.maxWidth * 0.3, child: IncenseSmoke(active: s.performed.contains(PujaOffering.dhoop))),
                                  if (s.performed.contains(PujaOffering.naivedya))
                                    Positioned(
                                      bottom: 14,
                                      right: c.maxWidth * 0.3,
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(shape: BoxShape.circle, color: context.divine.gold.withValues(alpha: 0.9)),
                                        child: const Text('🍯🥥', style: TextStyle(fontSize: 22)),
                                      ).animate().slideY(begin: 1, curve: Curves.easeOutBack, duration: 600.ms).fadeIn(),
                                    ),
                                  AartiOrbit(active: s.aartiActive, radius: avatar * 0.62),
                                  Positioned.fill(child: FlowerShower(trigger: serialOf(PujaOffering.pushp))),
                                  Positioned.fill(child: FlowerShower(trigger: s.completed ? 1 : 0, count: 90, duration: const Duration(seconds: 5))),
                                ],
                              );
                            },
                          ),
                        ),
                        _OfferingBar(state: s, primary: primary),
                      ],
                    ),
                  ),
                ),
                if (s.completed) _CompletionOverlay(deityName: d.nameHi, mantra: d.mantraHi),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OfferingBar extends StatelessWidget {
  const _OfferingBar({required this.state, required this.primary});
  final PujaState state;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PujaCubit>();
    final next = state.nextSuggested;
    return Container(
      padding: const EdgeInsets.fromLTRB(0, 14, 0, 12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.08))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Text(
                      next == null ? 'All offerings made. Complete your puja 🙏' : 'Next: ${next.hint}',
                      key: ValueKey(next),
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                ),
                Text('${state.performed.length}/${PujaOffering.values.length}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 36 + MediaQuery.textScalerOf(context).scale(56),
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: PujaOffering.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final o = PujaOffering.values[i];
                final done = state.performed.contains(o);
                final suggested = o == next;
                return Pressable(
                  onTap: () => o == PujaOffering.aarti && state.aartiActive ? cubit.stopAarti() : cubit.offer(o),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 72,
                    decoration: BoxDecoration(
                      color: done ? primary.withValues(alpha: 0.55) : Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: suggested ? context.divine.gold : Colors.white.withValues(alpha: 0.1), width: suggested ? 2 : 1),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(o.emoji, style: const TextStyle(fontSize: 26)),
                        const SizedBox(height: 4),
                        Text(
                          o.localized(context.l10n),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.script(o.localized(context.l10n), size: 12, color: Colors.white, weight: FontWeight.w600, height: 1.3),
                        ),
                      ],
                    ),
                  ),
                ).animate(target: suggested ? 1 : 0).shimmer(duration: 1400.ms, color: Colors.white24);
              },
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: state.progress),
                      duration: const Duration(milliseconds: 500),
                      builder: (_, v, _) => LinearProgressIndicator(value: v, minHeight: 8, color: context.divine.gold, backgroundColor: Colors.white12),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: context.divine.gold, foregroundColor: Colors.black, minimumSize: const Size(0, 46)),
                  onPressed: state.performed.length >= 3 ? cubit.complete : null,
                  child: const Text('Complete puja'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompletionOverlay extends StatelessWidget {
  const _CompletionOverlay({required this.deityName, required this.mantra});
  final String deityName;
  final String mantra;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.55),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(28),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(color: context.divine.card, borderRadius: BorderRadius.circular(28)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AnimatedDiya(size: 80),
              const SizedBox(height: 12),
              Text('पूजा सम्पन्न', style: AppTypography.devanagari(size: 30, color: context.colors.primary, height: 1.3)),
              Text('Your puja is complete', style: context.text.titleMedium),
              const SizedBox(height: 12),
              Text('May $deityName bless you and your family.\nTake prasad and share it with loved ones.',
                  textAlign: TextAlign.center, style: context.text.bodyMedium?.copyWith(height: 1.5)),
              const SizedBox(height: 10),
              Text(mantra, textAlign: TextAlign.center, style: AppTypography.script(mantra, size: 18, color: context.colors.primary)),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: OutlinedButton(onPressed: () => context.go(Routes.jaap), child: const Text('Naam jaap'))),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        context.read<PujaCubit>().onExit();
                        context.pop();
                      },
                      child: const Text('Jai ho 🙏'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.85, 0.85), curve: Curves.easeOutBack),
      ),
    );
  }
}
