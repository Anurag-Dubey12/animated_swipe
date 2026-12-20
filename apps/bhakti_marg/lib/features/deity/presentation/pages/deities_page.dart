import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/ads/ad_banner.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/divine_background.dart';
import '../cubit/deity_list_cubit.dart';
import '../widgets/deity_card.dart';

class DeitiesPage extends StatelessWidget {
  const DeitiesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DivineBackground(
        child: SafeArea(
          bottom: false,
          child: BlocBuilder<DeityListCubit, DeityListState>(
            builder: (context, s) {
              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Devi & Devta', style: Theme.of(context).textTheme.headlineMedium),
                          const SizedBox(height: 12),
                          SearchBar(
                            hintText: 'Search Ganesha, Mahadev, Radhe…',
                            leading: const Icon(Icons.search_rounded),
                            elevation: const WidgetStatePropertyAll(0),
                            onChanged: context.read<DeityListCubit>().search,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (s.status == LoadStatus.loading || s.status == LoadStatus.initial)
                    const SliverFillRemaining(child: LoadingView())
                  else if (s.status == LoadStatus.failure)
                    SliverFillRemaining(child: MessageView(title: 'Could not load', message: s.error, actionLabel: 'Retry', onAction: context.read<DeityListCubit>().load))
                  else if (s.visible.isEmpty)
                    const SliverFillRemaining(child: MessageView(title: 'No deity found', icon: Icons.search_off_rounded))
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                      sliver: SliverGrid.builder(
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 220, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: 0.82),
                        itemCount: s.visible.length,
                        itemBuilder: (context, i) => DeityCard(deity: s.visible[i])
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
}
