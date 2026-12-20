import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/ads/ad_banner.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/divine_background.dart';
import '../../domain/entities/prayer.dart';
import '../cubit/library_cubit.dart';
import '../widgets/prayer_tile.dart';

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DivineBackground(
        child: SafeArea(
          bottom: false,
          child: BlocBuilder<LibraryCubit, LibraryState>(
            builder: (context, s) {
              final cubit = context.read<LibraryCubit>();
              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Bhakti Library', style: Theme.of(context).textTheme.headlineMedium),
                          const SizedBox(height: 12),
                          SearchBar(
                            hintText: 'Search aarti, chalisa, mantra…',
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
                      height: 56,
                      child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        scrollDirection: Axis.horizontal,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(label: const Text('All'), selected: s.filter == null, onSelected: (_) => cubit.setFilter(null)),
                          ),
                          for (final t in PrayerType.values.where((t) => s.prayers.any((p) => p.type == t)))
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                avatar: Text(PrayerTile.emojiFor(t)),
                                label: Text(t.label),
                                selected: s.filter == t,
                                onSelected: (_) => cubit.setFilter(t),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (s.status == LoadStatus.loading || s.status == LoadStatus.initial)
                    const SliverFillRemaining(child: LoadingView())
                  else if (s.visible.isEmpty)
                    const SliverFillRemaining(child: MessageView(title: 'Nothing found', icon: Icons.search_off_rounded))
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                      sliver: SliverList.separated(
                        itemCount: s.visible.length,
                        separatorBuilder: (_, i) => i == 4 ? const AdBanner() : const SizedBox(height: 10),
                        itemBuilder: (_, i) => PrayerTile(prayer: s.visible[i]).animate(delay: (30 * i.clamp(0, 12)).ms).fadeIn().slideX(begin: 0.06),
                      ),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 32)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
