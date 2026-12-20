import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/routes.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/widgets/divine_background.dart';
import '../../../deity/presentation/cubit/deity_list_cubit.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../cubit/onboarding_cubit.dart';
import '../widgets/onboarding_steps.dart';

/// Six calm steps: language -> welcome -> what you can do -> Ishta Devta
/// (the app re-themes live) -> name & reminders -> a blessing to begin.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _pager = PageController();
  final _deities = sl<DeityListCubit>()..load();

  @override
  void dispose() {
    _pager.dispose();
    _deities.close();
    super.dispose();
  }

  Future<void> _finish(OnboardingState s) async {
    await context.read<SettingsCubit>().completeOnboarding(
          name: s.name,
          ishtaId: s.ishtaId ?? 'ganesha',
          reminders: s.reminders,
        );
    if (mounted) context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _deities,
      child: BlocConsumer<OnboardingCubit, OnboardingState>(
        listenWhen: (a, b) => a.page != b.page,
        listener: (context, s) => _pager.animateToPage(s.page, duration: const Duration(milliseconds: 550), curve: Curves.easeInOutCubic),
        builder: (context, s) {
          final cubit = context.read<OnboardingCubit>();
          return Scaffold(
            body: DivineBackground(
              child: SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                      child: Row(
                        children: [
                          AnimatedOpacity(
                            opacity: s.page > 0 ? 1 : 0,
                            duration: const Duration(milliseconds: 250),
                            child: IconButton(onPressed: s.page > 0 ? cubit.back : null, icon: const Icon(Icons.arrow_back_rounded)),
                          ),
                          const Spacer(),
                          if (s.page > 0 && s.page < OnboardingState.ishtaPage) TextButton(onPressed: () => cubit.goTo(OnboardingState.ishtaPage), child: Text(context.l10n.skip)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: PageView(
                        controller: _pager,
                        physics: const NeverScrollableScrollPhysics(),
                        children: const [
                          LanguageStep(),
                          WelcomeStep(),
                          FeaturesStep(),
                          IshtaStep(),
                          PersonaliseStep(),
                          BlessingStep(),
                        ],
                      ),
                    ),
                    _Dots(page: s.page),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: !s.canContinue ? null : () => s.isLast ? _finish(s) : cubit.next(),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            child: Text(
                              switch (s.page) {
                                1 => context.l10n.beginJourney,
                                OnboardingState.ishtaPage when s.ishtaId == null => context.l10n.chooseDeityFirst,
                                5 => context.l10n.enterMandir,
                                _ => context.l10n.continueLabel,
                              },
                              key: ValueKey('${s.page}${s.ishtaId}${context.l10n.languageCode}'),
                            ),
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: 400.ms),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.page});
  final int page;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < OnboardingState.pageCount; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == page ? 22 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == page ? context.colors.primary : context.colors.primary.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}
