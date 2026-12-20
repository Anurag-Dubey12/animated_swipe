import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/theme/divine_palette.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/divine_background.dart';
import '../../../../core/widgets/glow_om.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/premium.dart';
import '../cubit/premium_cubit.dart';

class PremiumPage extends StatefulWidget {
  const PremiumPage({super.key});

  @override
  State<PremiumPage> createState() => _PremiumPageState();
}

class _PremiumPageState extends State<PremiumPage> {
  @override
  void initState() {
    super.initState();
    context.read<PremiumCubit>().loadOffers();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    const gold = DivinePalette.swarna;
    return BlocConsumer<PremiumCubit, PremiumState>(
      listenWhen: (a, b) => b.lastEvent != null && a.lastEvent != b.lastEvent,
      listener: (context, s) {
        final e = s.lastEvent!;
        final msg = switch (e.outcome) {
          PurchaseOutcome.purchased || PurchaseOutcome.restored => l.plusActive,
          PurchaseOutcome.failed => e.message ?? l.storeUnavailable,
          _ => null,
        };
        if (msg != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      },
      builder: (context, s) => Scaffold(
        appBar: AppBar(title: const Text('Bhakti Plus')),
        body: DivineBackground(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            children: [
              const Center(child: GlowOm(size: 120)),
              const SizedBox(height: 8),
              Text('Bhakti Plus', textAlign: TextAlign.center, style: AppTypography.display(size: 34, color: gold.primary)),
              const SizedBox(height: 6),
              Text(l.plusSubtitle, textAlign: TextAlign.center, style: context.text.bodyLarge?.copyWith(color: context.colors.onSurfaceVariant)),
              const SizedBox(height: 20),
              DivineCard(
                child: Column(
                  children: [
                    for (final (e, t) in [('🚫', l.benefitNoAds), ('🎯', l.benefitSankalp), ('✨', l.benefitTheme), ('🙏', l.benefitSeva)])
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Text(e, style: const TextStyle(fontSize: 24)),
                        title: Text(t, style: context.text.titleSmall),
                      ),
                  ],
                ),
              ).animate().fadeIn().slideY(begin: 0.1),
              const SizedBox(height: 20),
              if (s.isPremium)
                DivineCard(child: Text(l.plusActive, textAlign: TextAlign.center, style: context.text.titleMedium))
              else if (s.loadingOffers)
                const Center(child: CircularProgressIndicator())
              else if (s.offers.isEmpty)
                MessageView(title: l.storeUnavailable, icon: Icons.storefront_outlined, actionLabel: l.retry, onAction: context.read<PremiumCubit>().loadOffers)
              else
                for (final o in s.offers)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _OfferButton(offer: o, busy: s.busy, label: o.plan == PremiumPlan.lifetime ? l.lifetime : l.yearly, badge: o.plan == PremiumPlan.lifetime ? l.bestValue : null),
                  ),
              const SizedBox(height: 8),
              TextButton(onPressed: s.busy ? null : context.read<PremiumCubit>().restore, child: Text(l.restorePurchases)),
              const SizedBox(height: 8),
              Text(
                'Payment is handled by Google Play / App Store. The yearly plan renews automatically until cancelled from your store account.',
                textAlign: TextAlign.center,
                style: context.text.labelSmall?.copyWith(color: context.colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OfferButton extends StatelessWidget {
  const _OfferButton({required this.offer, required this.busy, required this.label, this.badge});
  final PremiumOffer offer;
  final bool busy;
  final String label;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    const gold = DivinePalette.swarna;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        SizedBox(
          width: double.infinity,
          height: 64,
          child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: gold.primary, foregroundColor: Colors.white),
            onPressed: busy ? null : () => context.read<PremiumCubit>().buy(offer),
            child: Row(
              children: [
                Expanded(child: Text(label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
                Text(offer.price, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ),
        if (badge != null)
          Positioned(
            top: -10,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(color: gold.secondary, borderRadius: BorderRadius.circular(12)),
              child: Text(badge!, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
            ),
          ),
      ],
    );
  }
}
