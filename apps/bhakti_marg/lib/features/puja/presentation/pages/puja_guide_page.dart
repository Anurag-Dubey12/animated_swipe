import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/divine_background.dart';

/// A simple, tradition-neutral daily home puja (panchopachara) guide.
class PujaGuidePage extends StatelessWidget {
  const PujaGuidePage({super.key});

  static const _samagri = [
    'Diya with ghee or oil, and a wick', 'Incense (agarbatti / dhoop)', 'Fresh flowers and a small garland',
    'Kumkum, haldi and chandan', 'Akshat (unbroken rice)', 'A small kalash or lota of clean water',
    'Naivedya: fruit, sweets or mishri', 'Bell (ghanti) and, if available, a conch (shankh)', 'Camphor (kapur) for aarti',
  ];

  static const _steps = [
    ('Shuddhi', 'शुद्धि', 'Bathe or wash hands and feet. Clean the altar and sit facing east or north. Sprinkle a little water around to purify the space.'),
    ('Deep prajvalan', 'दीप प्रज्वलन', 'Light the diya. The lamp represents knowledge dispelling darkness and is kept burning through the puja.'),
    ('Sankalp', 'संकल्प', 'Take a little water in the right palm, state your name and the intention of the puja, and release the water.'),
    ('Ganesh vandana', 'गणेश वंदना', 'Begin by remembering Shri Ganesha: "Vakratunda mahakaya…" so the worship is free of obstacles.'),
    ('Avahan & asan', 'आवाहन', 'Invite the deity with folded hands and offer a seat in your heart and on the altar.'),
    ('Panchopachara', 'पंचोपचार', 'Offer the five: gandha (chandan/kumkum), pushpa (flowers), dhoopa (incense), deepa (lamp) and naivedya (food).'),
    ('Mantra & path', 'मंत्र जाप', "Chant the deity's mantra (ideally one mala of 108), or read a chalisa / stotra."),
    ('Aarti', 'आरती', 'Wave the lit camphor or diya clockwise in front of the deity while singing the aarti and ringing the bell.'),
    ('Pradakshina & pranam', 'प्रदक्षिणा', 'Turn around clockwise in place, then bow down with gratitude.'),
    ('Kshama prarthana', 'क्षमा प्रार्थना', 'Ask forgiveness for any mistakes in the worship, then distribute prasad.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daily puja vidhi')),
      body: DivineBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
          children: [
            Text('A simple daily home puja that anyone can follow. Family and regional traditions vary, so follow your elders where they differ.',
                style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant)),
            const SectionHeader(title: 'Puja samagri'),
            DivineCard(
              child: Column(
                children: [
                  for (final item in _samagri)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(children: [const Text('🌼  '), Expanded(child: Text(item))]),
                    ),
                ],
              ),
            ),
            const SectionHeader(title: 'Steps'),
            for (var i = 0; i < _steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        CircleAvatar(radius: 16, backgroundColor: context.colors.primary, child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
                        if (i < _steps.length - 1) Container(width: 2, height: 70, color: context.colors.primary.withValues(alpha: 0.2)),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DivineCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${_steps[i].$1}  ·  ', style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                            Text(_steps[i].$2, style: AppTypography.devanagari(size: 15, color: context.colors.primary, height: 1.3)),
                            const SizedBox(height: 6),
                            Text(_steps[i].$3, style: context.text.bodyMedium?.copyWith(height: 1.5)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate(delay: (60 * i).ms).fadeIn().slideX(begin: 0.06),
          ],
        ),
      ),
    );
  }
}
