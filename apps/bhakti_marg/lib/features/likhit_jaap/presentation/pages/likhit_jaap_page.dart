import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/utils/date_x.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/divine_background.dart';
import '../../../../core/widgets/flower_shower.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/likhit_naam.dart';
import '../cubit/likhit_jaap_cubit.dart';

/// Likhit naam jaap: the devotee fills a notebook page of 108 names, one tap
/// at a time. A traditional practice (e.g. Ram naam lekhan) made digital.
class LikhitJaapPage extends StatelessWidget {
  const LikhitJaapPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BlocConsumer<LikhitJaapCubit, LikhitJaapState>(
      listenWhen: (a, b) => b.pagesCelebrated > a.pagesCelebrated,
      listener: (context, s) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('${l.pageComplete} · ${s.pagesForNaam} ${l.pages}'))),
      builder: (context, s) {
        final cubit = context.read<LikhitJaapCubit>();
        if (!s.loaded) return Scaffold(appBar: AppBar(title: Text(l.likhitJaap)), body: const LoadingView());
        return Scaffold(
          appBar: AppBar(title: Text(l.likhitJaap)),
          body: DivineBackground(
            showMandala: false,
            child: Stack(
              children: [
                Column(
                  children: [
                    SizedBox(
                      height: 52,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        children: [
                          for (final n in LikhitNaam.all)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(n.text, style: AppTypography.script(n.text, size: 15)),
                                tooltip: n.label,
                                selected: s.naam == n,
                                onSelected: (_) => cubit.choose(n),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          _stat(context, l.today, compactCount(s.today)),
                          _stat(context, l.total, compactCount(s.total)),
                          _stat(context, l.pages, '${s.pagesForNaam}'),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                        child: _NotebookPage(naam: s.naam, filled: s.onPage, onWrite: cubit.write),
                      ),
                    ),
                    Text(l.tapPaperToWrite, textAlign: TextAlign.center, style: context.text.labelMedium?.copyWith(color: context.colors.onSurfaceVariant)),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                        child: SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: FilledButton.icon(
                            onPressed: cubit.write,
                            icon: const Text('✍️', style: TextStyle(fontSize: 20)),
                            label: Text('${l.write} · ${s.naam.text}', style: AppTypography.script(s.naam.text, size: 18, weight: FontWeight.w700, color: context.colors.onPrimary)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                IgnorePointer(child: FlowerShower(trigger: s.pagesCelebrated)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _stat(BuildContext context, String label, String value) => Expanded(
        child: Column(
          children: [
            Text(value, style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: context.colors.primary)),
            Text(label, style: context.text.labelSmall?.copyWith(color: context.colors.onSurfaceVariant)),
          ],
        ),
      );
}

class _NotebookPage extends StatelessWidget {
  const _NotebookPage({required this.naam, required this.filled, required this.onWrite});
  final LikhitNaam naam;
  final int filled;
  final VoidCallback onWrite;

  static const _cols = 9;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;
    final paper = dark ? const Color(0xFF2A2420) : const Color(0xFFFFF8E7);
    final ink = dark ? const Color(0xFFFFC46B) : const Color(0xFFB3261E);
    final line = dark ? Colors.white10 : const Color(0x22B3261E);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onWrite,
      child: Container(
        decoration: BoxDecoration(
          color: paper,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: line),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: dark ? 0.3 : 0.08), blurRadius: 18, offset: const Offset(0, 6))],
        ),
        padding: const EdgeInsets.all(10),
        child: LayoutBuilder(
          builder: (context, c) {
            const rows = LikhitNaam.perPage ~/ _cols;
            final cellW = c.maxWidth / _cols;
            final cellH = c.maxHeight / rows;
            return Stack(
              children: [
                for (var r = 1; r < rows; r++)
                  Positioned(top: r * cellH, left: 0, right: 0, child: Container(height: 1, color: line)),
                for (var i = 0; i < filled; i++)
                  Positioned(
                    left: (i % _cols) * cellW,
                    top: (i ~/ _cols) * cellH,
                    width: cellW,
                    height: cellH,
                    child: _cell(naam.text, ink, animate: i == filled - 1),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _cell(String text, Color ink, {required bool animate}) {
    final w = Padding(
      padding: const EdgeInsets.all(2),
      child: FittedBox(child: Text(text, style: AppTypography.script(text, size: 18, color: ink, weight: FontWeight.w600, height: 1.1))),
    );
    return animate ? w.animate(key: ValueKey(text.hashCode ^ filled)).fadeIn(duration: 220.ms).scale(begin: const Offset(1.6, 1.6), curve: Curves.easeOutBack) : w;
  }
}
