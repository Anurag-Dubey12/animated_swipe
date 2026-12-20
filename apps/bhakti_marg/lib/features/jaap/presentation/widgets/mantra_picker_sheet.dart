import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../domain/entities/jaap_mantra.dart';

Future<JaapMantra?> showMantraPicker(BuildContext context, List<JaapMantra> mantras, JaapMantra? selected) {
  return showModalBottomSheet<JaapMantra>(
    context: context,
    isScrollControlled: true,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      builder: (context, controller) => ListView.builder(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        itemCount: mantras.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
              child: Text('Choose a naam / mantra', style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            );
          }
          final m = mantras[i - 1];
          final sel = m.id == selected?.id;
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            color: sel ? context.colors.primary.withValues(alpha: 0.1) : null,
            child: ListTile(
              onTap: () => Navigator.pop(context, m),
              title: Text(m.textHi, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.script(m.textHi, size: 18, height: 1.4)),
              subtitle: Text(m.text),
              trailing: sel ? Icon(Icons.check_circle_rounded, color: context.colors.primary) : null,
            ),
          );
        },
      ),
    ),
  );
}

Future<int?> showTargetPicker(BuildContext context, int current) {
  return showModalBottomSheet<int>(
    context: context,
    builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Session target', style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final t in AppConstants.jaapTargets)
                ChoiceChip(
                  label: Text(t == 108 ? '108 · 1 mala' : t % 108 == 0 ? '$t · ${t ~/ 108} malas' : '$t'),
                  selected: t == current,
                  onSelected: (_) => Navigator.pop(context, t),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
