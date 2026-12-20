import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/utils/date_x.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/divine_background.dart';
import '../../../../core/widgets/flower_shower.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../cubit/jaap_cubit.dart';
import '../widgets/mala_ring.dart';
import '../widgets/mantra_picker_sheet.dart';

class JaapPage extends StatefulWidget {
  const JaapPage({super.key, this.initialMantraId, this.deityId});
  final String? initialMantraId;
  final String? deityId;

  @override
  State<JaapPage> createState() => _JaapPageState();
}

class _JaapPageState extends State<JaapPage> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 550));

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsCubit>().state.settings;
    final cubit = context.read<JaapCubit>();
    cubit.init(preferredMantraId: widget.initialMantraId, deityId: widget.deityId ?? settings.ishtaDeityId, defaultTarget: settings.defaultJaapTarget);
    if (widget.deityId != null && cubit.state.status == LoadStatus.success) {
      final m = cubit.state.mantras.where((m) => m.deityId == widget.deityId).firstOrNull;
      if (m != null) cubit.selectMantra(m);
    }
    if (settings.keepScreenOnDuringJaap) WakelockPlus.enable().catchError((Object _) {});
  }

  @override
  void didUpdateWidget(covariant JaapPage old) {
    super.didUpdateWidget(old);
    if (widget.deityId != old.deityId && widget.deityId != null) {
      final cubit = context.read<JaapCubit>();
      final m = cubit.state.mantras.where((m) => m.deityId == widget.deityId).firstOrNull;
      if (m != null) cubit.selectMantra(m);
    }
  }

  @override
  void dispose() {
    WakelockPlus.disable().catchError((Object _) {});
    _pulse.dispose();
    super.dispose();
  }

  void _tap() {
    context.read<JaapCubit>().increment();
    _pulse.forward(from: 0);
  }

  Future<void> _finish() async {
    final session = await context.read<JaapCubit>().finishSession();
    if (!mounted || session == null) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('🙏 Saved ${session.count} jaap of ${session.mantraText}'),
      action: SnackBarAction(label: 'History', onPressed: () => context.push(Routes.jaapHistory)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<JaapCubit, JaapState>(
      listenWhen: (a, b) => a.malaCelebration != b.malaCelebration && b.malaCelebration > 0,
      listener: (context, s) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(s.targetReached && s.count == s.target ? '🎯 Target of ${s.target} reached. Jai ho!' : '📿 Mala ${s.malas} complete!'),
        ));
      },
      builder: (context, s) {
        if (s.status != LoadStatus.success) return const Scaffold(body: LoadingView());
        final m = s.mantra;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Naam Jaap'),
            actions: [
              IconButton(tooltip: 'History & stats', onPressed: () => context.push(Routes.jaapHistory), icon: const Icon(Icons.insights_rounded)),
              IconButton(
                tooltip: 'Target',
                onPressed: () async {
                  final t = await showTargetPicker(context, s.target);
                  if (t != null && context.mounted) context.read<JaapCubit>().setTarget(t);
                },
                icon: const Icon(Icons.flag_outlined),
              ),
            ],
          ),
          body: DivineBackground(
            showMandala: false,
            child: Stack(
              children: [
                Positioned.fill(child: FlowerShower(trigger: s.malaCelebration)),
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () async {
                          final picked = await showMantraPicker(context, s.mantras, m);
                          if (picked != null && context.mounted) context.read<JaapCubit>().selectMantra(picked);
                        },
                        child: Ink(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(color: context.divine.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: context.divine.cardBorder)),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(m?.textHi ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.script(m?.textHi ?? '', size: 20, color: context.colors.primary, height: 1.4)),
                                    Text(m?.text ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.bodySmall),
                                  ],
                                ),
                              ),
                              const Icon(Icons.swap_horiz_rounded),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Semantics(
                        button: true,
                        label: 'Count one jaap. Current count ${s.count}',
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _tap,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  AnimatedBuilder(
                                    animation: _pulse,
                                    builder: (context, _) => MalaRing(
                                      beadInMala: s.beadInMala,
                                      targetProgress: s.progress,
                                      pulse: _pulse.value,
                                      primary: context.colors.primary,
                                      glow: context.divine.glow,
                                    ),
                                  ),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AnimatedSwitcher(
                                        duration: const Duration(milliseconds: 180),
                                        transitionBuilder: (child, a) => ScaleTransition(
                                          scale: Tween(begin: 1.25, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)),
                                          child: FadeTransition(opacity: a, child: child),
                                        ),
                                        child: Text(
                                          '${s.count}',
                                          key: ValueKey(s.count),
                                          style: context.text.displayLarge?.copyWith(fontWeight: FontWeight.w800, color: context.colors.primary, fontFeatures: const [FontFeature.tabularFigures()]),
                                        ),
                                      ),
                                      Text('of ${s.target}', style: context.text.titleSmall?.copyWith(color: context.colors.onSurfaceVariant)),
                                      const SizedBox(height: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                        decoration: BoxDecoration(color: context.colors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                                        child: Text('📿 ${s.malas} mala · bead ${s.beadInMala}/108', style: context.text.labelMedium),
                                      ),
                                      const SizedBox(height: 10),
                                      Text('Tap anywhere on the mala', style: context.text.labelSmall?.copyWith(color: context.colors.onSurfaceVariant))
                                          .animate(target: s.count == 0 ? 1 : 0)
                                          .fadeIn(),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                      child: Row(
                        children: [
                          IconButton.filledTonal(tooltip: 'Undo', onPressed: s.count == 0 ? null : context.read<JaapCubit>().undo, icon: const Icon(Icons.undo_rounded)),
                          const SizedBox(width: 10),
                          IconButton.filledTonal(
                            tooltip: 'Reset',
                            onPressed: s.count == 0
                                ? null
                                : () async {
                                    final ok = await showDialog<bool>(
                                      context: context,
                                      builder: (c) => AlertDialog(
                                        title: const Text('Reset count?'),
                                        content: const Text('This session will not be saved.'),
                                        actions: [
                                          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                                          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Reset')),
                                        ],
                                      ),
                                    );
                                    if (ok == true && context.mounted) context.read<JaapCubit>().reset();
                                  },
                            icon: const Icon(Icons.restart_alt_rounded),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: s.count == 0 ? null : _finish,
                              icon: const Icon(Icons.check_rounded),
                              label: const Text('Complete & save'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text('Today: ${compactCount(s.todayTotal)} names', style: context.text.labelLarge?.copyWith(color: context.colors.onSurfaceVariant)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
