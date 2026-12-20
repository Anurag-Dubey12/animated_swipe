import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/animated_diya.dart';
import '../../../../core/widgets/deity_avatar.dart';
import '../../../../core/widgets/flower_shower.dart';
import '../../../../core/widgets/glow_om.dart';
import '../../../../core/widgets/language_picker.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/pressable.dart';
import '../../../deity/presentation/cubit/deity_list_cubit.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../cubit/onboarding_cubit.dart';

class _StepScaffold extends StatelessWidget {
  const _StepScaffold({required this.title, required this.subtitle, required this.child});
  final String title;
  final String subtitle;
  final Widget child;


  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Text(title, style: AppTypography.script(title, size: 28, weight: FontWeight.w700, color: context.colors.onSurface, height: 1.3)).animate().fadeIn(duration: 500.ms).slideY(begin: 0.2),
          const SizedBox(height: 8),
          Text(subtitle, style: context.text.bodyLarge?.copyWith(color: context.colors.onSurfaceVariant)).animate().fadeIn(delay: 150.ms),
          const SizedBox(height: 20),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class LanguageStep extends StatelessWidget {
  const LanguageStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _StepScaffold(
      title: '🙏  ${l.chooseLanguage}',
      subtitle: l.languageSubtitle,
      child: const LanguageGrid(),
    );
  }
}

class WelcomeStep extends StatelessWidget {
  const WelcomeStep({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const GlowOm(size: 220).animate().fadeIn(duration: 800.ms).scale(begin: const Offset(0.85, 0.85)),
          const SizedBox(height: 28),
          Text('॥ श्री गणेशाय नमः ॥', style: AppTypography.devanagari(size: 20, color: context.colors.primary)).animate().fadeIn(delay: 300.ms),
          const SizedBox(height: 12),
          Text(context.l10n.welcomeTitle, textAlign: TextAlign.center, style: AppTypography.script(context.l10n.welcomeTitle, size: 30, weight: FontWeight.w700, color: context.colors.onSurface, height: 1.3))
              .animate()
              .fadeIn(delay: 450.ms)
              .slideY(begin: 0.2),
          const SizedBox(height: 12),
          Text(
            context.l10n.welcomeBody,
            textAlign: TextAlign.center,
            style: context.text.bodyLarge?.copyWith(color: context.colors.onSurfaceVariant, height: 1.5),
          ).animate().fadeIn(delay: 650.ms),
        ],
      ),
    );
  }
}

class FeaturesStep extends StatelessWidget {
  const FeaturesStep({super.key});

  static const _items = [
    ('🪔', 'Virtual puja', 'Offer flowers, light the diya, ring the bell and perform aarti in your own mandir.'),
    ('📿', 'Naam jaap mala', 'A 108-bead digital mala with sound, haptics, streaks and history.'),
    ('🎵', 'Aarti & mantra library', 'Lyrics in Devanagari with meaning, plus ambient audio for meditation.'),
    ('🌙', 'Panchang & vrat', 'Tithi, nakshatra, Rahu Kaal and Ekadashi reminders, calculated on device.'),
    ('🏠', 'Home-screen widgets', 'Daily darshan and your jaap count right on your home screen.'),
  ];

  @override
  Widget build(BuildContext context) {
    return _StepScaffold(
      title: 'Everything for your sadhana',
      subtitle: 'Simple, calm and always available, even offline.',
      child: ListView.separated(
        itemCount: _items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final (emoji, title, body) = _items[i];
          return Container(
            padding: const EdgeInsets.all(16),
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
                  child: Text(emoji, style: const TextStyle(fontSize: 24)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(body, style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant)),
                    ],
                  ),
                ),
              ],
            ),
          ).animate(delay: (120 * i).ms).fadeIn(duration: 400.ms).slideX(begin: 0.15, curve: Curves.easeOutCubic);
        },
      ),
    );
  }
}

class IshtaStep extends StatelessWidget {
  const IshtaStep({super.key});

  @override
  Widget build(BuildContext context) {
    final selected = context.select((OnboardingCubit c) => c.state.ishtaId);
    return _StepScaffold(
      title: context.l10n.chooseIshta,
      subtitle: context.l10n.ishtaSubtitle,
      child: BlocBuilder<DeityListCubit, DeityListState>(
        builder: (context, state) {
          if (state.status != LoadStatus.success) return const Center(child: AnimatedDiya());
          final lang = context.l10n.languageCode;
          final list = state.visible;
          return Column(
            children: [
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final f in DeityFilter.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          visualDensity: VisualDensity.compact,
                          label: Text(_filterLabel(context.l10n, f)),
                          selected: state.filter == f,
                          onSelected: (_) => context.read<DeityListCubit>().setFilter(f),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(child: GridView.builder(
            padding: const EdgeInsets.only(bottom: 12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.82),
            itemCount: list.length,
            itemBuilder: (context, i) {
              final d = list[i];
              final isSel = d.id == selected;
              return Pressable(
                onTap: () {
                  context.read<OnboardingCubit>().chooseIshta(d.id);
                  context.read<SettingsCubit>().setIshtaDeity(d.id); // live re-theme
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSel ? Color(d.primaryColor).withValues(alpha: 0.12) : context.divine.card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: isSel ? Color(d.primaryColor) : context.divine.cardBorder, width: isSel ? 2 : 1),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedScale(
                        scale: isSel ? 1.08 : 1,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutBack,
                        child: DeityAvatar(symbol: d.symbol, primary: Color(d.primaryColor), secondary: Color(d.secondaryColor), imageUrl: d.imageUrl, size: 58),
                      ),
                      const SizedBox(height: 8),
                      Text(d.localName(lang), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.script(d.localName(lang), size: 13, weight: FontWeight.w600, height: 1.3)),
                      Text(d.secondaryName(lang), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.script(d.secondaryName(lang), size: 11, color: context.colors.onSurfaceVariant, height: 1.3)),
                    ],
                  ),
                ),
              ).animate(delay: (25 * i.clamp(0, 15)).ms).fadeIn().scale(begin: const Offset(0.9, 0.9));
            },
          )),
            ],
          );
        },
      ),
    );
  }
}

String _filterLabel(AppLocalizations l, DeityFilter f) => switch (f) {
      DeityFilter.all => l.all,
      DeityFilter.devi => l.devi,
      DeityFilter.saintsGurus => l.saintsGurus,
      DeityFilter.hindu => l.traditionHindu,
      DeityFilter.sikh => l.traditionSikh,
      DeityFilter.jain => l.traditionJain,
      DeityFilter.buddhist => l.traditionBuddhist,
    };

class PersonaliseStep extends StatefulWidget {
  const PersonaliseStep({super.key});

  @override
  State<PersonaliseStep> createState() => _PersonaliseStepState();
}

class _PersonaliseStepState extends State<PersonaliseStep> {
  late final _name = TextEditingController(text: context.read<OnboardingCubit>().state.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<OnboardingCubit>().state;
    return _StepScaffold(
      title: 'A little about you',
      subtitle: 'So we can greet you and gently remind you of your practice.',
      child: ListView(
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Your name (optional)', prefixIcon: Icon(Icons.person_outline_rounded)),
            onChanged: context.read<OnboardingCubit>().setName,
          ).animate().fadeIn().slideY(begin: 0.2),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(color: context.divine.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: context.divine.cardBorder)),
            child: SwitchListTile(
              value: s.reminders,
              onChanged: context.read<OnboardingCubit>().setReminders,
              title: const Text('Daily puja reminders'),
              subtitle: const Text('Morning puja at 6:30 AM and sandhya aarti at 7:00 PM'),
              secondary: const Icon(Icons.notifications_active_outlined),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          ).animate(delay: 120.ms).fadeIn().slideY(begin: 0.2),
          const SizedBox(height: 16),
          Text(
            'Your practice is saved on this device and, once you sign in, safely synced to the cloud.',
            style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class BlessingStep extends StatelessWidget {
  const BlessingStep({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<OnboardingCubit>().state;
    final name = s.name.trim().isEmpty ? 'Bhakt' : s.name.trim();
    final visible = s.page == 4;
    return Stack(
      children: [
        Positioned.fill(child: FlowerShower(trigger: visible ? 1 : 0, count: 60)),
        Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AnimatedDiya(size: 110),
                const SizedBox(height: 24),
                Text('शुभ आरम्भ', style: AppTypography.devanagari(size: 34, color: context.colors.primary, height: 1.3)),
                const SizedBox(height: 8),
                Text('Welcome, $name', style: AppTypography.display(size: 28, color: context.colors.onSurface)),
                const SizedBox(height: 14),
                Text(
                  'May every day begin with light and end in gratitude.\nYour mandir is ready.',
                  textAlign: TextAlign.center,
                  style: context.text.bodyLarge?.copyWith(color: context.colors.onSurfaceVariant, height: 1.5),
                ),
              ],
            ).animate(target: visible ? 1 : 0).fadeIn(duration: 700.ms).scale(begin: const Offset(0.92, 0.92), curve: Curves.easeOutBack),
          ),
        ),
      ],
    );
  }
}
