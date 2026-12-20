import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/divine_background.dart';
import '../../../../core/widgets/flower_shower.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/tirtha.dart';
import '../cubit/tirtha_cubit.dart';

class TirthaPage extends StatefulWidget {
  const TirthaPage({super.key});

  @override
  State<TirthaPage> createState() => _TirthaPageState();
}

class _TirthaPageState extends State<TirthaPage> {
  int _celebrate = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.read<TirthaCubit>();
    return Scaffold(
      appBar: AppBar(title: Text(l.tirtha)),
      body: DivineBackground(
        showMandala: false,
        child: Stack(
          children: [
            BlocBuilder<TirthaCubit, TirthaState>(
              builder: (context, s) {
                if (s.status != LoadStatus.success) {
                  return s.status == LoadStatus.failure
                      ? MessageView(title: l.noResults, message: s.error, actionLabel: l.retry, onAction: cubit.load)
                      : const LoadingView();
                }
                final visible = s.visible;
                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                        child: Text(l.tirthaSubtitle, style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant)),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        // Grows with the user's text size so tiles never clip.
                        height: 40 + MediaQuery.textScalerOf(context).scale(66),
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          children: [
                            for (final c in TirthaCircuit.all.where((c) => s.tirthas.any((t) => t.categories.contains(c.id))))
                              _CircuitTile(circuit: c, visited: s.visitedIn(c.id), listed: s.tirthas.where((t) => t.categories.contains(c.id)).length, selected: s.filter == c.id),
                          ],
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                        child: SearchBar(
                          hintText: l.search,
                          leading: const Icon(Icons.search_rounded),
                          elevation: const WidgetStatePropertyAll(0),
                          onChanged: cubit.search,
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 52,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          children: [
                            for (final (id, label) in [
                              (TirthaFilter.all, l.all),
                              (TirthaFilter.wishlist, '${l.wishlist} · ${s.marks.wishlist.length}'),
                              (TirthaFilter.visited, '${l.visited} · ${s.marks.visited.length}'),
                            ])
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(label: Text(label), selected: s.filter == id, onSelected: (_) => cubit.setFilter(id)),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (visible.isEmpty)
                      SliverFillRemaining(hasScrollBody: false, child: MessageView(title: l.noResults, icon: Icons.travel_explore_rounded))
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                        sliver: SliverList.separated(
                          itemCount: visible.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (_, i) => _TirthaCard(
                            tirtha: visible[i],
                            visited: s.marks.visited.contains(visible[i].id),
                            wished: s.marks.wishlist.contains(visible[i].id),
                            onVisited: () async {
                              if (await cubit.toggleVisited(visible[i].id)) setState(() => _celebrate++);
                            },
                          ).animate(delay: (30 * i.clamp(0, 10)).ms).fadeIn().slideY(begin: 0.06),
                        ),
                      ),
                  ],
                );
              },
            ),
            IgnorePointer(child: FlowerShower(trigger: _celebrate, count: 28)),
          ],
        ),
      ),
    );
  }
}

class _CircuitTile extends StatelessWidget {
  const _CircuitTile({required this.circuit, required this.visited, required this.listed, required this.selected});
  final TirthaCircuit circuit;
  final int visited;
  final int listed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final total = circuit.total == 0 ? listed : circuit.total;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => context.read<TirthaCubit>().setFilter(selected ? TirthaFilter.all : circuit.id),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 132,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? context.colors.primary.withValues(alpha: 0.14) : context.divine.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? context.colors.primary : context.divine.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(circuit.emoji, style: const TextStyle(fontSize: 22)),
              const Spacer(),
              Text(circuit.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
              Text('$visited / $total', style: context.text.labelSmall?.copyWith(color: context.colors.primary, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}

class _TirthaCard extends StatelessWidget {
  const _TirthaCard({required this.tirtha, required this.visited, required this.wished, required this.onVisited});
  final Tirtha tirtha;
  final bool visited;
  final bool wished;
  final VoidCallback onVisited;

  Future<void> _directions() async {
    final uri = Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': '${tirtha.lat},${tirtha.lng}'});
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final emoji = switch (tirtha.tradition) { 'sikh' => '☬', 'jain' => '🙏', 'buddhist' => '☸', _ => '🛕' };
    return DivineCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          shape: const RoundedRectangleBorder(),
          leading: CircleAvatar(
            backgroundColor: visited ? Colors.green.withValues(alpha: 0.15) : context.colors.primary.withValues(alpha: 0.1),
            child: Text(visited ? '✅' : emoji),
          ),
          title: Text(tirtha.name, style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          subtitle: Text('${tirtha.nameNative} · ${tirtha.place}, ${tirtha.state}', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.script(tirtha.nameNative, size: 12, color: context.colors.onSurfaceVariant, height: 1.4)),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tirtha.description, style: context.text.bodyMedium?.copyWith(height: 1.5)),
            const SizedBox(height: 8),
            Text('🗓️  ${tirtha.bestTime}', style: context.text.labelMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(label: Text(l.visited), selected: visited, onSelected: (_) => onVisited(), avatar: visited ? null : const Icon(Icons.check_circle_outline_rounded, size: 18)),
                FilterChip(
                  label: Text(l.wishlist),
                  selected: wished,
                  onSelected: visited ? null : (_) => context.read<TirthaCubit>().toggleWishlist(tirtha.id),
                  avatar: wished ? null : const Icon(Icons.bookmark_border_rounded, size: 18),
                ),
                ActionChip(avatar: const Icon(Icons.directions_rounded, size: 18), label: Text(l.openInMaps), onPressed: _directions),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
