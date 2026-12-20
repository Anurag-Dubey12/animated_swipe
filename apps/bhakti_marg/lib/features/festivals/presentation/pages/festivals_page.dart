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
    final loc = PanchangLocation.byName(context.read<SettingsCubit>().state.settings.locationName);
    context.read<FestivalsCubit>().load(loc).then((_) {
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
          title: const Text('Festivals & Vrat'),
          bottom: const TabBar(tabs: [Tab(text: 'Festivals'), Tab(text: 'Vrat calendar')]),
          actions: [
            BlocBuilder<SettingsCubit, SettingsState>(
              builder: (context, s) => IconButton(
                tooltip: 'Vrat reminders',
                icon: Icon(s.settings.vratReminders ? Icons.notifications_active_rounded : Icons.notifications_none_rounded),
                onPressed: () async {
                  final on = !s.settings.vratReminders;
                  await context.read<SettingsCubit>().setVratReminders(on);
                  if (!context.mounted) return;
                  if (on) await context.read<FestivalsCubit>().scheduleVratReminders();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(on ? 'You will be reminded the evening before each vrat and festival.' : 'Vrat reminders turned off.'),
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
              if (s.status == LoadStatus.failure) return MessageView(title: 'Could not load festivals', message: s.error);
              return TabBarView(children: [_FestivalList(items: s.festivals), _VratList(items: s.vratDays)]);
            },
          ),
        ),
      ),
    );
  }
}

class _FestivalList extends StatelessWidget {
  const _FestivalList({required this.items});
  final List<Festival> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const MessageView(title: 'No upcoming festivals', message: 'New dates will appear here once they are published.');
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: items.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        if (i == items.length) {
          return Column(children: [
            const AdBanner(),
            Text('Dates follow North Indian panchang and can differ by a day by region. Tentative dates are marked.',
                textAlign: TextAlign.center, style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant)),
          ]);
        }
        final f = items[i];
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
            Text(f.nameHi, style: AppTypography.devanagari(size: 18)),
            const SizedBox(height: 4),
            Text(f.date.pretty + (f.isTentative ? '  (tentative)' : ''), style: context.text.labelLarge),
            const SizedBox(height: 16),
            Text(f.description, style: context.text.bodyLarge?.copyWith(height: 1.5)),
            if (f.rituals.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text('How to observe', style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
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
                label: const Text('Perform puja for this festival'),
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
