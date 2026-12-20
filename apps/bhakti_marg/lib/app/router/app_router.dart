import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/audio_player/presentation/pages/now_playing_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/deity/presentation/cubit/deity_detail_cubit.dart';
import '../../features/deity/presentation/cubit/deity_list_cubit.dart';
import '../../features/deity/presentation/pages/deities_page.dart';
import '../../features/deity/presentation/pages/deity_detail_page.dart';
import '../../features/favorites/presentation/pages/favorites_page.dart';
import '../../features/festivals/presentation/cubit/festivals_cubit.dart';
import '../../features/festivals/presentation/pages/festivals_page.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/home/presentation/pages/home_shell.dart';
import '../../features/jaap/presentation/cubit/jaap_history_cubit.dart';
import '../../features/jaap/presentation/pages/jaap_history_page.dart';
import '../../features/jaap/presentation/pages/jaap_page.dart';
import '../../features/likhit_jaap/presentation/cubit/likhit_jaap_cubit.dart';
import '../../features/likhit_jaap/presentation/pages/likhit_jaap_page.dart';
import '../../features/onboarding/presentation/cubit/onboarding_cubit.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/onboarding/presentation/pages/splash_page.dart';
import '../../features/panchang/presentation/cubit/panchang_cubit.dart';
import '../../features/panchang/presentation/pages/panchang_page.dart';
import '../../features/prayer/presentation/cubit/library_cubit.dart';
import '../../features/prayer/presentation/cubit/prayer_detail_cubit.dart';
import '../../features/prayer/presentation/pages/library_page.dart';
import '../../features/prayer/presentation/pages/prayer_detail_page.dart';
import '../../features/profile/presentation/cubit/profile_cubit.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/puja/presentation/cubit/puja_cubit.dart';
import '../../features/puja/presentation/pages/puja_guide_page.dart';
import '../../features/puja/presentation/pages/puja_page.dart';
import '../../features/premium/presentation/cubit/premium_cubit.dart';
import '../../features/premium/presentation/pages/premium_page.dart';
import '../../features/sankalp/presentation/cubit/sankalp_cubit.dart';
import '../../features/sankalp/presentation/pages/sankalp_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/tirtha/presentation/cubit/tirtha_cubit.dart';
import '../../features/tirtha/presentation/pages/tirtha_page.dart';
import '../di/injection.dart';
import 'routes.dart';

abstract final class AppRouter {
  static final rootKey = GlobalKey<NavigatorState>();

  static GoRouter create() => GoRouter(
        navigatorKey: rootKey,
        initialLocation: Routes.splash,
        routes: [
          GoRoute(path: Routes.splash, pageBuilder: (c, s) => _fade(s, const SplashPage())),
          GoRoute(
            path: Routes.onboarding,
            pageBuilder: (c, s) => _fade(s, BlocProvider(create: (_) => sl<OnboardingCubit>(), child: const OnboardingPage())),
          ),
          StatefulShellRoute.indexedStack(
            builder: (context, state, shell) => HomeShell(shell: shell),
            branches: [
              StatefulShellBranch(routes: [
                GoRoute(
                  path: Routes.home,
                  builder: (c, s) => BlocProvider(create: (_) => sl<HomeCubit>(), child: const HomePage()),
                ),
              ]),
              StatefulShellBranch(routes: [
                GoRoute(
                  path: Routes.deities,
                  builder: (c, s) => BlocProvider(create: (_) => sl<DeityListCubit>()..load(), child: const DeitiesPage()),
                ),
              ]),
              StatefulShellBranch(routes: [
                GoRoute(path: Routes.jaap, builder: (c, s) => JaapPage(initialMantraId: s.uri.queryParameters['mantra'], deityId: s.uri.queryParameters['deity'])),
              ]),
              StatefulShellBranch(routes: [
                GoRoute(
                  path: Routes.library,
                  builder: (c, s) => BlocProvider(create: (_) => sl<LibraryCubit>()..load(), child: const LibraryPage()),
                ),
              ]),
              StatefulShellBranch(routes: [
                GoRoute(
                  path: Routes.profile,
                  builder: (c, s) => BlocProvider(create: (_) => sl<ProfileCubit>()..load(), child: const ProfilePage()),
                ),
              ]),
            ],
          ),
          GoRoute(
            parentNavigatorKey: rootKey,
            path: '/deity/:id',
            pageBuilder: (c, s) => _slide(
              s,
              BlocProvider(create: (_) => sl<DeityDetailCubit>()..load(s.pathParameters['id']!), child: const DeityDetailPage()),
            ),
          ),
          GoRoute(
            parentNavigatorKey: rootKey,
            path: '/puja/:id',
            pageBuilder: (c, s) => _fade(
              s,
              BlocProvider(create: (_) => sl<PujaCubit>()..load(s.pathParameters['id']!), child: const PujaPage()),
            ),
          ),
          GoRoute(
            parentNavigatorKey: rootKey,
            path: '/prayer/:id',
            pageBuilder: (c, s) => _slide(
              s,
              BlocProvider(create: (_) => sl<PrayerDetailCubit>()..load(s.pathParameters['id']!), child: const PrayerDetailPage()),
            ),
          ),
          GoRoute(
            parentNavigatorKey: rootKey,
            path: Routes.festivals,
            pageBuilder: (c, s) => _slide(s, BlocProvider(create: (_) => sl<FestivalsCubit>(), child: const FestivalsPage())),
          ),
          GoRoute(
            parentNavigatorKey: rootKey,
            path: Routes.panchang,
            pageBuilder: (c, s) => _slide(s, BlocProvider(create: (_) => sl<PanchangCubit>(), child: const PanchangPage())),
          ),
          GoRoute(
            parentNavigatorKey: rootKey,
            path: Routes.jaapHistory,
            pageBuilder: (c, s) => _slide(s, BlocProvider(create: (_) => sl<JaapHistoryCubit>()..load(), child: const JaapHistoryPage())),
          ),
          GoRoute(parentNavigatorKey: rootKey, path: Routes.settings, pageBuilder: (c, s) => _slide(s, const SettingsPage())),
          GoRoute(parentNavigatorKey: rootKey, path: Routes.login, pageBuilder: (c, s) => _slide(s, const LoginPage())),
          GoRoute(parentNavigatorKey: rootKey, path: Routes.favorites, pageBuilder: (c, s) => _slide(s, const FavoritesPage())),
          GoRoute(parentNavigatorKey: rootKey, path: Routes.pujaGuide, pageBuilder: (c, s) => _slide(s, const PujaGuidePage())),
          GoRoute(
            parentNavigatorKey: rootKey,
            path: Routes.sankalp,
            pageBuilder: (c, s) => _slide(s, BlocProvider(create: (_) => sl<SankalpCubit>()..load(), child: const SankalpPage())),
          ),
          GoRoute(
            parentNavigatorKey: rootKey,
            path: Routes.likhitJaap,
            pageBuilder: (c, s) => _slide(
              s,
              BlocProvider(create: (_) => sl<LikhitJaapCubit>()..load(naamId: s.uri.queryParameters['naam']), child: const LikhitJaapPage()),
            ),
          ),
          GoRoute(
            parentNavigatorKey: rootKey,
            path: Routes.tirtha,
            pageBuilder: (c, s) => _slide(s, BlocProvider(create: (_) => sl<TirthaCubit>()..load(), child: const TirthaPage())),
          ),
          GoRoute(
            parentNavigatorKey: rootKey,
            path: Routes.premium,
            pageBuilder: (c, s) => _rise(s, BlocProvider.value(value: sl<PremiumCubit>()..loadOffers(), child: const PremiumPage())),
          ),
          GoRoute(parentNavigatorKey: rootKey, path: Routes.nowPlaying, pageBuilder: (c, s) => _rise(s, const NowPlayingPage())),
        ],
      );

  static CustomTransitionPage<void> _fade(GoRouterState s, Widget child) => CustomTransitionPage(
        key: s.pageKey,
        transitionDuration: const Duration(milliseconds: 500),
        child: child,
        transitionsBuilder: (context, a, _, child) => FadeTransition(opacity: CurvedAnimation(parent: a, curve: Curves.easeOut), child: child),
      );

  static CustomTransitionPage<void> _slide(GoRouterState s, Widget child) => CustomTransitionPage(
        key: s.pageKey,
        transitionDuration: const Duration(milliseconds: 420),
        reverseTransitionDuration: const Duration(milliseconds: 320),
        child: child,
        transitionsBuilder: (context, a, _, child) {
          final curved = CurvedAnimation(parent: a, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(position: Tween(begin: const Offset(0.08, 0), end: Offset.zero).animate(curved), child: child),
          );
        },
      );

  static CustomTransitionPage<void> _rise(GoRouterState s, Widget child) => CustomTransitionPage(
        key: s.pageKey,
        transitionDuration: const Duration(milliseconds: 450),
        child: child,
        transitionsBuilder: (context, a, _, child) {
          final curved = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
          return SlideTransition(position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(curved), child: child);
        },
      );
}
