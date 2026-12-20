import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/ads/ad_banner.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/divine_background.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/deity.dart';
import '../cubit/deity_list_cubit.dart';
import '../widgets/deity_card.dart';

class DeitiesPage extends StatelessWidget {
  const DeitiesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.read<DeityListCubit>();
    return Scaffold(
      body: DivineBackground(
        child: SafeArea(
          bottom: false,
          child: BlocBuilder<DeityListCubit, DeityListState>(
            builder: (context, s) {
              final visible = s.visible;
              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: Text(l.navDeities, style: AppTypography.script(l.navDeities, size: 30, weight: FontWeight.w700))),
                              _RegionButton(selected: s.regionId),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SearchBar(
                            hintText: l.searchDeities,
                            leading: const Icon(Icons.search_rounded),
                            elevation: const WidgetStatePropertyAll(0),
                            onChanged: cubit.search,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 52,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        children: [
                          for (final f in DeityFilter.values)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: ChoiceChip(
                                label: Text(_filterLabel(l, f)),
                                selected: s.filter == f,
                                onSelected: (_) => cubit.setFilter(f),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (s.status == LoadStatus.loading || s.status == LoadStatus.initial)
                    const SliverFillRemaining(child: LoadingView())
                  else if (s.status == LoadStatus.failure)
                    SliverFillRemaining(child: MessageView(title: l.noResults, message: s.error, actionLabel: l.retry, onAction: cubit.load))
                  else if (visible.isEmpty)
                    SliverFillRemaining(child: MessageView(title: l.noResults, icon: Icons.search_off_rounded))
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                      sliver: SliverGrid.builder(
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 220, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: 0.78),
                        itemCount: visible.length,
                        itemBuilder: (context, i) => DeityCard(key: ValueKey(visible[i].id), deity: visible[i])
                            .animate(delay: (35 * i.clamp(0, 12)).ms)
                            .fadeIn(duration: 350.ms)
                            .slideY(begin: 0.12, curve: Curves.easeOutCubic),
                      ),
                    ),
                  const SliverToBoxAdapter(child: AdBanner()),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  static String _filterLabel(AppLocalizations l, DeityFilter f) => switch (f) {
        DeityFilter.all => l.all,
        DeityFilter.devi => l.devi,
        DeityFilter.saintsGurus => l.saintsGurus,
        DeityFilter.hindu => l.traditionHindu,
        DeityFilter.sikh => l.traditionSikh,
        DeityFilter.jain => l.traditionJain,
        DeityFilter.buddhist => l.traditionBuddhist,
      };
}

class _RegionButton extends StatelessWidget {
  const _RegionButton({required this.selected});
  final String? selected;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final region = DeityRegion.all.where((r) => r.id == selected).firstOrNull;
    return ActionChip(
      avatar: Icon(Icons.place_outlined, size: 18, color: context.colors.primary),
      label: Text(region?.name ?? l.region),
      onPressed: () async {
        final cubit = context.read<DeityListCubit>();
        final picked = await showModalBottomSheet<String>(
          context: context,
          showDragHandle: true,
          isScrollControlled: true,
          builder: (sheet) => DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.6,
            builder: (_, controller) => ListView(
              controller: controller,
              children: [
                ListTile(
                  leading: const Icon(Icons.public_rounded),
                  title: Text(l.allRegions),
                  trailing: selected == null ? const Icon(Icons.check_rounded) : null,
                  onTap: () => Navigator.pop(sheet, ''),
                ),
                for (final r in DeityRegion.all)
                  ListTile(
                    title: Text(r.name),
                    subtitle: Text(r.nativeName, style: AppTypography.script(r.nativeName, size: 14)),
                    trailing: selected == r.id ? const Icon(Icons.check_rounded) : null,
                    onTap: () => Navigator.pop(sheet, r.id),
                  ),
              ],
            ),
          ),
        );
        if (picked != null) cubit.setRegion(picked.isEmpty ? null : picked);
      },
    );
  }
}
