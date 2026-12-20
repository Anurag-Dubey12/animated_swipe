import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/services/ads/ad_banner.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/utils/date_x.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/divine_background.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../deity/domain/entities/deity.dart';
import '../../../panchang/domain/entities/panchang.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../domain/entities/festival.dart';
import '../cubit/festivals_cubit.dart';
import '../widgets/festival_card.dart';

class FestivalsPage extends StatefulWidget {
  const FestivalsPage({super.key});

  @override
  State<FestivalsPage> createState() => _FestivalsPageState();
}

class _FestivalsPageState extends State<FestivalsPage> {
  @override
  void initState() {
    super.initState();
    final st = context.read<SettingsCubit>().state;
    final loc = PanchangLocation.byName(st.settings.locationName);
    context.read<FestivalsCubit>().load(loc, languageCode: st.languageCode).then((_) {
      if (mounted && context.read<SettingsCubit>().state.settings.vratReminders) {
        context.read<FestivalsCubit>().scheduleVratReminders();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.festivals),
          bottom: TabBar(tabs: [Tab(text: context.l10n.festivals), Tab(text: context.l10n.vratCalendar)]),
          actions: [
            BlocBuilder<SettingsCubit, SettingsState>(
              builder: (context, s) => IconButton(
                tooltip: context.l10n.vratReminders,
                icon: Icon(s.settings.vratReminders ? Icons.notifications_active_rounded : Icons.notifications_none_rounded),
                onPressed: () async {
                  final on = !s.settings.vratReminders;
                  await context.read<SettingsCubit>().setVratReminders(on);
                  if (!context.mounted) return;
                  if (on) await context.read<FestivalsCubit>().scheduleVratReminders();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(on ? context.l10n.remindersOn : context.l10n.remindersOff),
                  ));
                },
              ),
            ),
          ],
        ),
        body: DivineBackground(
          showMandala: false,
          child: BlocBuilder<FestivalsCubit, FestivalsState>(
            builder: (context, s) {
              if (s.status == LoadStatus.loading || s.status == LoadStatus.initial) return const LoadingView();
              if (s.status == LoadStatus.failure) return MessageView(title: context.l10n.couldNotLoad, message: s.error);
              return TabBarView(children: [_FestivalList(items: s.festivals, onlyRelevant: s.onlyRelevant), _VratList(items: s.vratDays)]);
            },
          ),
        ),
      ),
    );
  }
}

class _FestivalList extends StatelessWidget {
  const _FestivalList({required this.items, required this.onlyRelevant});
  final List<Festival> items;
  final bool onlyRelevant;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final filters = Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Wrap(spacing: 8, children: [
        ChoiceChip(label: Text(l.forYou), selected: onlyRelevant, onSelected: (_) => context.read<FestivalsCubit>().showAll(false)),
        ChoiceChip(label: Text(l.allIndia), selected: !onlyRelevant, onSelected: (_) => context.read<FestivalsCubit>().showAll(true)),
      ]),
    );
    if (items.isEmpty) return ListView(padding: const EdgeInsets.all(20), children: [filters, MessageView(title: l.noUpcomingFestivals)]);
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: items.length + 2,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        if (i == 0) return filters;
        if (i == items.length + 1) {
          return Column(children: [
            const AdBanner(),
            Text(l.festivalNote, textAlign: TextAlign.center, style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant)),
          ]);
        }
        final f = items[i - 1];
        return FestivalCard(festival: f, onTap: () => _showDetails(context, f)).animate(delay: (40 * i.clamp(0, 10)).ms).fadeIn().slideY(begin: 0.1);
      },
    );
  }

  void _showDetails(BuildContext context, Festival f) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          children: [
            Text(f.name, style: AppTypography.display(size: 28, color: context.colors.primary)),
            if (f.localName(context.l10n.languageCode) != f.name)
              Text(f.localName(context.l10n.languageCode), style: AppTypography.script(f.localName(context.l10n.languageCode), size: 18)),
            const SizedBox(height: 4),
            Text(f.date.pretty + (f.isTentative ? '  (${context.l10n.tentative})' : ''), style: context.text.labelLarge),
            if (!f.isPanIndian)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  '📍 ${[for (final r in DeityRegion.all) if (f.regions.contains(r.id)) r.label(context.l10n.languageCode)].join(', ')}',
                  style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
                ),
              ),
            const SizedBox(height: 16),
            Text(f.description, style: context.text.bodyLarge?.copyWith(height: 1.5)),
            if (f.rituals.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(context.l10n.howToObserve, style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              for (final r in f.rituals)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('🪔  '),
                    Expanded(child: Text(r, style: context.text.bodyMedium)),
                  ]),
                ),
            ],
            if (f.deityIds.isNotEmpty) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  context.push(Routes.puja(f.deityIds.first));
                },
                icon: const Text('🪔'),
                label: Text(context.l10n.pujaForFestival),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _VratList extends StatelessWidget {
  const _VratList({required this.items});
  final List<VratDay> items;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: items.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        if (i == 0) {
          return Text(
            'Calculated on your device from the tithi at sunrise. Observances may differ by a day for Smarta / Vaishnava traditions; please confirm with your local panchang.',
            style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
          );
        }
        final v = items[i - 1];
        final emoji = switch (v.type) {
          VratType.ekadashi => '🌿',
          VratType.purnima => '🌕',
          VratType.amavasya => '🌑',
          VratType.pradosh => '🔱',
          _ => '🐘',
        };
        return DivineCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 26)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${v.type.label}  ·  ${v.type.labelHi}', style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    Text('${v.lunarMonth} ${v.paksha == Paksha.shukla ? 'Shukla' : 'Krishna'} paksha', style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant)),
                  ],
                ),
              ),
              Text(v.date.short, style: context.text.labelLarge?.copyWith(color: context.colors.primary, fontWeight: FontWeight.w700)),
            ],
          ),
        );
      },
    );
  }
}
