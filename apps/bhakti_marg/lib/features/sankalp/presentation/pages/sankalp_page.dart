import 'package:clock/clock.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/utils/date_x.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/divine_background.dart';
import '../../../../core/widgets/flower_shower.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/sankalp.dart';
import '../cubit/sankalp_cubit.dart';
import '../widgets/progress_ring.dart';
import '../widgets/new_sankalp_sheet.dart';

class SankalpPage extends StatefulWidget {
  const SankalpPage({super.key});

  @override
  State<SankalpPage> createState() => _SankalpPageState();
}

class _SankalpPageState extends State<SankalpPage> {
  int _celebrate = 0;

  Future<void> _new() async {
    final result = await showNewSankalpSheet(context);
    if (!mounted || result == null) return;
    if (result == SankalpStartResult.needsPremium) {
      final l = context.l10n;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(l.premiumLimit),
        action: SnackBarAction(label: 'Bhakti Plus', onPressed: () => context.push(Routes.premium)),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.sankalp)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _new,
        icon: const Icon(Icons.add_rounded),
        label: Text(l.newSankalp),
      ),
      body: DivineBackground(
        showMandala: false,
        child: Stack(
          children: [
            BlocBuilder<SankalpCubit, SankalpState>(
              builder: (context, s) {
                if (s.status == LoadStatus.loading || s.status == LoadStatus.initial) return const LoadingView();
                if (s.items.isEmpty) {
                  return MessageView(title: l.sankalpSubtitle, message: l.emptySankalp, icon: Icons.flag_outlined, actionLabel: l.newSankalp, onAction: _new);
                }
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                  children: [
                    if (s.active.isNotEmpty) ...[
                      SectionHeader(title: '${l.active} · ${s.active.length}'),
                      for (final (i, x) in s.active.indexed)
                        _SankalpCard(sankalp: x, onFulfilled: () => setState(() => _celebrate++))
                            .animate(delay: (60 * i).ms)
                            .fadeIn()
                            .slideY(begin: 0.1),
                    ],
                    if (s.completed.isNotEmpty) ...[
                      SectionHeader(title: '${l.completed} · ${s.completed.length}'),
                      for (final x in s.completed) _SankalpCard(sankalp: x),
                    ],
                    if (s.lapsed.isNotEmpty) ...[
                      SectionHeader(title: l.lapsed),
                      for (final x in s.lapsed) Opacity(opacity: 0.6, child: _SankalpCard(sankalp: x)),
                    ],
                  ],
                );
              },
            ),
            IgnorePointer(child: FlowerShower(trigger: _celebrate)),
          ],
        ),
      ),
    );
  }
}

class _SankalpCard extends StatelessWidget {
  const _SankalpCard({required this.sankalp, this.onFulfilled});
  final Sankalp sankalp;
  final VoidCallback? onFulfilled;

  static String emoji(SankalpKind k) => switch (k) {
        SankalpKind.jaap => '📿',
        SankalpKind.paath => '📖',
        SankalpKind.likhit => '✍️',
        SankalpKind.vrat => '🌙',
        SankalpKind.custom => '🎯',
      };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = sankalp;
    final now = clock.now();
    final primary = context.colors.primary;
    final active = s.isActive(now);
    final goal = s.todayGoal(now);
    final doneToday = s.doneOn(now);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Dismissible(
        key: ValueKey(s.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          decoration: BoxDecoration(color: context.colors.errorContainer, borderRadius: BorderRadius.circular(24)),
          child: Icon(Icons.delete_outline_rounded, color: context.colors.onErrorContainer),
        ),
        confirmDismiss: (_) => showDialog<bool>(
          context: context,
          builder: (d) => AlertDialog(
            title: Text('${l.delete}?'),
            content: Text(s.title),
            actions: [
              TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.cancel)),
              FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(l.delete)),
            ],
          ),
        ),
        onDismissed: (_) => context.read<SankalpCubit>().remove(s.id),
        child: DivineCard(
          child: Column(
            children: [
              Row(
                children: [
                  ProgressRing(
                    value: s.fraction,
                    color: s.isComplete ? Colors.green.shade600 : primary,
                    child: s.isComplete
                        ? const Text('🌸', style: TextStyle(fontSize: 28))
                        : Text('${(s.fraction * 100).floor()}%', style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${emoji(s.kind)}  ${s.title}', maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.script(s.title, size: 15, weight: FontWeight.w700, height: 1.35)),
                        const SizedBox(height: 4),
                        Text('${compactCount(s.progress)} / ${compactCount(s.target)}', style: context.text.titleMedium?.copyWith(color: primary, fontWeight: FontWeight.w800)),
                        Text(
                          active
                              ? '${l.day} ${s.dayNumber(now)}/${s.durationDays} · ${s.daysLeft(now)} ${l.daysLeft}'
                              : '${s.startDate.short} – ${s.endDate.short}',
                          style: context.text.labelSmall?.copyWith(color: context.colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (active) ...[
                const Divider(height: 24),
                // Progress on top, actions below: stays tidy in long languages
                // and with large accessibility text.
                Text(l.todayGoal, style: context.text.labelSmall?.copyWith(color: context.colors.onSurfaceVariant)),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(value: goal == 0 ? 1 : (doneToday / goal).clamp(0, 1), minHeight: 8),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(child: Text('${compactCount(doneToday)} / ${compactCount(goal)}', style: context.text.labelSmall)),
                    Flexible(
                      flex: 3,
                      child: Wrap(alignment: WrapAlignment.end, crossAxisAlignment: WrapCrossAlignment.center, spacing: 4, children: _actions(context, l)),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _actions(BuildContext context, AppLocalizations l) => switch (sankalp.kind) {
        SankalpKind.jaap => [
            FilledButton.tonal(
              onPressed: () => context.go(sankalp.refId.isEmpty ? Routes.jaap : Routes.jaapWith(sankalp.refId)),
              child: Text(l.chantNow),
            ),
          ],
        SankalpKind.likhit => [
            FilledButton.tonal(
              onPressed: () => context.push(sankalp.refId.isEmpty ? Routes.likhitJaap : '${Routes.likhitJaap}?naam=${sankalp.refId}'),
              child: Text(l.writeNow),
            ),
          ],
        _ => [
            IconButton(
              tooltip: '-1',
              onPressed: sankalp.doneOn(clock.now()) > 0 ? () => context.read<SankalpCubit>().mark(sankalp.id, -1) : null,
              icon: const Icon(Icons.remove_circle_outline_rounded),
            ),
            FilledButton.icon(
              onPressed: () async {
                final fulfilled = await context.read<SankalpCubit>().mark(sankalp.id, 1);
                if (fulfilled) onFulfilled?.call();
              },
              icon: const Icon(Icons.check_rounded),
              label: const Text('+1'),
            ),
          ],
      };
}
