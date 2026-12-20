import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/divine_colors.dart';
import '../../../../core/utils/date_x.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/divine_background.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../domain/entities/panchang.dart';
import '../cubit/panchang_cubit.dart';
import '../widgets/moon_phase.dart';

class PanchangPage extends StatefulWidget {
  const PanchangPage({super.key});

  @override
  State<PanchangPage> createState() => _PanchangPageState();
}

class _PanchangPageState extends State<PanchangPage> {
  @override
  void initState() {
    super.initState();
    final name = context.read<SettingsCubit>().state.settings.locationName;
    context.read<PanchangCubit>().load(location: PanchangLocation.byName(name));
  }

  Future<void> _pickLocation(PanchangLocation current) async {
    final picked = await showModalBottomSheet<PanchangLocation>(
      context: context,
      builder: (context) => ListView(
        children: [
          for (final l in PanchangLocation.presets)
            ListTile(
              title: Text(l.name),
              trailing: l == current ? const Icon(Icons.check_rounded) : null,
              onTap: () => Navigator.pop(context, l),
            ),
        ],
      ),
    );
    if (picked == null || !mounted) return;
    context.read<SettingsCubit>().setLocation(picked.name);
    context.read<PanchangCubit>().load(location: picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = DateFormat.jm();
    return Scaffold(
      appBar: AppBar(title: const Text('Panchang')),
      body: DivineBackground(
        child: BlocBuilder<PanchangCubit, PanchangState>(
          builder: (context, s) {
            final p = s.panchang;
            if (p == null) return const LoadingView();
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                Row(
                  children: [
                    IconButton.filledTonal(onPressed: () => context.read<PanchangCubit>().shiftDays(-1), icon: const Icon(Icons.chevron_left_rounded)),
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () async {
                          final d = await showDatePicker(context: context, initialDate: s.date, firstDate: DateTime(2000), lastDate: DateTime(2100));
                          if (d != null && context.mounted) context.read<PanchangCubit>().load(date: d);
                        },
                        child: Column(children: [
                          Text(s.date.pretty, style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                          Text('${p.vaar} · tap to pick a date', style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant)),
                        ]),
                      ),
                    ),
                    IconButton.filledTonal(onPressed: () => context.read<PanchangCubit>().shiftDays(1), icon: const Icon(Icons.chevron_right_rounded)),
                  ],
                ),
                const SizedBox(height: 20),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: DivineCard(
                    key: ValueKey(p.date),
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        MoonPhase(tithiIndex: p.tithiIndex, size: 72),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.tithiName, style: context.text.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: context.colors.primary)),
                              Text(p.pakshaLabel, style: context.text.titleSmall),
                              Text('${p.lunarMonth} month (amanta)', style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant)),
                              if (p.isEkadashi || p.isPurnima || p.isAmavasya)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(p.isEkadashi ? '🌿 Ekadashi vrat' : p.isPurnima ? '🌕 Purnima' : '🌑 Amavasya',
                                      style: context.text.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _grid(context, [
                  ('Nakshatra', p.nakshatra, '✨'),
                  ('Yoga', p.yoga, '🧘'),
                  ('Karana', p.karana, '🌓'),
                  ('Vaar', p.vaar, '📅'),
                ]),
                const SectionHeader(title: 'Sun & muhurat'),
                _grid(context, [
                  ('Sunrise', t.format(p.sunrise), '🌅'),
                  ('Sunset', t.format(p.sunset), '🌇'),
                  ('Brahma muhurta', '${t.format(p.brahmaMuhurta.start)} – ${t.format(p.brahmaMuhurta.end)}', '🕉️'),
                  ('Abhijit muhurta', '${t.format(p.abhijitMuhurta.start)} – ${t.format(p.abhijitMuhurta.end)}', '☀️'),
                  ('Rahu Kaal (avoid)', '${t.format(p.rahuKaal.start)} – ${t.format(p.rahuKaal.end)}', '⚠️'),
                ]),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.place_outlined),
                  title: Text(p.locationName),
                  subtitle: const Text('Change city for sunrise-based timings'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _pickLocation(s.location),
                ),
                Text(
                  'Calculated on device with standard astronomical formulas (Lahiri ayanamsa). Times are shown in your phone\'s time zone and may differ by a few minutes from printed panchangs.',
                  style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
                ),
              ],
            ).animate().fadeIn();
          },
        ),
      ),
    );
  }

  Widget _grid(BuildContext context, List<(String, String, String)> items) => GridView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        // Tile height follows the text size: label + up to two lines of value.
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          mainAxisExtent: 30 + MediaQuery.textScalerOf(context).scale(58),
        ),
        children: [
          for (final (label, value, e) in items)
            DivineCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('$e  $label', style: context.text.labelSmall?.copyWith(color: context.colors.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  Text(value, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
        ],
      );
}
