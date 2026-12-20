import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/home_widget_service.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/widgets/animated_diya.dart';
import '../../../../core/widgets/divine_background.dart';
import '../../../../core/widgets/glow_om.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2400), () {
      if (!mounted) return;
      final done = context.read<SettingsCubit>().state.settings.onboardingComplete;
      final fromWidget = sl<HomeWidgetService>().pendingRoute;
      sl<HomeWidgetService>().pendingRoute = null;
      context.go(done ? (fromWidget ?? Routes.home) : Routes.onboarding);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DivineBackground(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const GlowOm(size: 200).animate().fadeIn(duration: 900.ms).scale(begin: const Offset(0.8, 0.8), curve: Curves.easeOutBack),
              const SizedBox(height: 24),
              Text(AppConstants.appName, style: AppTypography.display(size: 40, color: context.colors.primary))
                  .animate(delay: 500.ms)
                  .fadeIn(duration: 700.ms)
                  .slideY(begin: 0.3, curve: Curves.easeOutCubic),
              const SizedBox(height: 6),
              Text(AppConstants.appTagline, style: context.text.bodyLarge?.copyWith(color: context.colors.onSurfaceVariant))
                  .animate(delay: 900.ms)
                  .fadeIn(duration: 700.ms),
              const SizedBox(height: 48),
              const AnimatedDiya(size: 44).animate(delay: 1200.ms).fadeIn().scale(),
            ],
          ),
        ),
      ),
    );
  }
}
