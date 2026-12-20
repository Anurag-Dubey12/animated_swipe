import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/settings/presentation/cubit/settings_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_typography.dart';
import '../theme/divine_colors.dart';
import 'pressable.dart';

/// Grid of languages written in their own script. Selecting one re-renders
/// the whole app immediately.
class LanguageGrid extends StatelessWidget {
  const LanguageGrid({super.key, this.includeSystem = true, this.shrinkWrap = false});
  final bool includeSystem;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final current = context.select((SettingsCubit c) => c.state.settings.languageCode);
    final items = <(String, String, String)>[
      if (includeSystem) ('', '📱', context.l10n.systemLanguage),
      for (final l in AppLocalizations.languages) (l.code, l.nativeName, l.englishName),
    ];
    return GridView.builder(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      padding: const EdgeInsets.only(bottom: 12),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 180, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.9),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final (code, native, english) = items[i];
        final selected = code == current;
        return Pressable(
          onTap: () => context.read<SettingsCubit>().setLanguage(code),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: selected ? context.colors.primary.withValues(alpha: 0.14) : context.divine.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: selected ? context.colors.primary : context.divine.cardBorder, width: selected ? 2 : 1),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FittedBox(child: Text(native, style: AppTypography.script(native, size: 20, weight: FontWeight.w700, height: 1.3))),
                Text(english, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.labelSmall?.copyWith(color: context.colors.onSurfaceVariant)),
              ],
            ),
          ),
        ).animate(delay: (30 * i).ms).fadeIn().scale(begin: const Offset(0.92, 0.92));
      },
    );
  }
}
