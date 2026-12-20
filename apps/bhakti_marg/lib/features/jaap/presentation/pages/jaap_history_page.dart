import 'package:echo_animated_swipe/echo_animated_swipe.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/utils/date_x.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/divine_background.dart';
import '../../domain/entities/jaap_stats.dart';
import '../cubit/jaap_history_cubit.dart';

class JaapHistoryPage extends StatefulWidget {
  const JaapHistoryPage({super.key});

  @override
  State<JaapHistoryPage> createState() => _JaapHistoryPageState();
}

class _JaapHistoryPageState extends State<JaapHistoryPage> {
  final _swipe = SwipeController();

  @override
  void dispose() {
    _swipe.dispose();
    super.dispose();
  }

  Future<void> _delete(String id) async {
    final cubit = context.read<JaapHistoryCubit>();
    final removed = await cubit.delete(id);
    if (!mounted || removed == null) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Text('Session deleted'),
      action: SnackBarAction(label: 'Undo', onPressed: () => cubit.restore(removed)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('EEE d MMM · h:mm a');
    return Scaffold(
      appBar: AppBar(title: const Text('Jaap history')),
      body: DivineBackground(
        showMandala: false,
        child: BlocBuilder<JaapHistoryCubit, JaapHistoryState>(
          builder: (context, s) {
            if (s.status == LoadStatus.loading && s.sessions.isEmpty) return const LoadingView();
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _StatsHeader(stats: s.stats)),
                if (s.sessions.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: MessageView(title: 'No sessions yet', message: 'Your completed jaap sessions will appear here.', icon: Icons.blur_circular_rounded),
                  )
                else ...[
                  const SliverToBoxAdapter(child: SectionHeader(title: 'Sessions · swipe left to delete')),
                  SliverList.builder(
                    itemCount: s.sessions.length,
                    itemBuilder: (context, i) {
                      final x = s.sessions[i];
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                        child: SwipeableListItem(
                          itemId: x.id,
                          controller: _swipe,
                          cornerRadius: 20,
                          rightActions: [
                            SwipeAction(
                              id: 'delete',
                              isPrimary: true,
                              backgroundColor: const Color(0xFFD64545),
                              icon: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                              label: 'Delete',
                              onTap: () => _delete(x.id),
                            ),
                          ],
                          child: DivineCard(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: context.colors.primary.withValues(alpha: 0.12),
                                  child: Text('${x.malas}', style: TextStyle(color: context.colors.primary, fontWeight: FontWeight.w800)),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(x.mantraText, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.script(x.mantraText, size: 16, height: 1.4)),
                                      Text('${fmt.format(x.startedAt)} · ${formatDuration(x.duration)}', style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant)),
                                    ],
                                  ),
                                ),
                                Text('${x.count}', style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: context.colors.primary)),
                              ],
                            ),
                          ),
                        ),
                      ).animate(delay: (25 * i.clamp(0, 14)).ms).fadeIn().slideY(begin: 0.1);
                    },
                  ),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatsHeader extends StatelessWidget {
  const _StatsHeader({required this.stats});
  final JaapStats stats;

  @override
  Widget build(BuildContext context) {
    final maxDay = stats.last7Days.fold<int>(1, (a, b) => b > a ? b : a);
    final labels = List.generate(7, (i) => DateFormat.E().format(DateTime.now().subtract(Duration(days: 6 - i))).substring(0, 2));
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        children: [
          Row(
            children: [
              _tile(context, compactCount(stats.totalCount), 'total names'),
              const SizedBox(width: 10),
              _tile(context, '${stats.totalMalas}', 'malas'),
              const SizedBox(width: 10),
              _tile(context, '${stats.currentStreak}🔥', 'day streak'),
            ],
          ),
          const SizedBox(height: 10),
          DivineCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Last 7 days', style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 120,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 0; i < 7; i++)
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (stats.last7Days[i] > 0) Text(compactCount(stats.last7Days[i]), style: context.text.labelSmall),
                              const SizedBox(height: 4),
                              TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: stats.last7Days[i] / maxDay),
                                duration: Duration(milliseconds: 500 + i * 60),
                                curve: Curves.easeOutCubic,
                                builder: (_, v, _) => Container(
                                  height: 4 + 76 * v,
                                  margin: const EdgeInsets.symmetric(horizontal: 6),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6),
                                    color: i == 6 ? context.colors.primary : context.colors.primary.withValues(alpha: 0.35),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(labels[i], style: context.text.labelSmall?.copyWith(color: context.colors.onSurfaceVariant)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text('Longest streak ${stats.longestStreak} days · ${formatDuration(stats.totalDuration)} in jaap',
              style: context.text.labelMedium?.copyWith(color: context.colors.onSurfaceVariant)),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, String v, String l) => Expanded(
        child: DivineCard(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(children: [
            Text(v, style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: context.colors.primary)),
            Text(l, style: context.text.labelSmall),
          ]),
        ),
      );
}
