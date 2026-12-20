import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/services/home_widget_service.dart';
import '../core/theme/app_theme.dart';
import '../features/audio_player/presentation/cubit/audio_player_cubit.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/favorites/presentation/cubit/favorites_cubit.dart';
import '../features/jaap/presentation/cubit/jaap_cubit.dart';
import '../features/premium/presentation/cubit/premium_cubit.dart';
import '../features/settings/presentation/cubit/settings_cubit.dart';
import 'di/injection.dart';
import 'router/app_router.dart';
import '../l10n/app_localizations.dart';

class BhaktiApp extends StatefulWidget {
  const BhaktiApp({super.key});

  @override
  State<BhaktiApp> createState() => _BhaktiAppState();
}

class _BhaktiAppState extends State<BhaktiApp> {
  late final _router = AppRouter.create();
  StreamSubscription<String>? _widgetTaps;

  @override
  void initState() {
    super.initState();
    _widgetTaps = sl<HomeWidgetService>().taps.listen(_router.go);
  }

  @override
  void dispose() {
    _widgetTaps?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<SettingsCubit>()),
        BlocProvider.value(value: sl<AuthCubit>()),
        BlocProvider.value(value: sl<FavoritesCubit>()),
        BlocProvider.value(value: sl<AudioPlayerCubit>()),
        BlocProvider.value(value: sl<JaapCubit>()),
        BlocProvider.value(value: sl<PremiumCubit>()),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        buildWhen: (a, b) => a.palette != b.palette || a.themeMode != b.themeMode || a.locale != b.locale,
        builder: (context, state) => MaterialApp.router(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(state.palette, Brightness.light),
          darkTheme: AppTheme.build(state.palette, Brightness.dark),
          themeMode: state.themeMode,
          // Smooth cross-fade when the Ishta Devta (and so the palette) changes.
          themeAnimationDuration: const Duration(milliseconds: 700),
          themeAnimationCurve: Curves.easeInOutCubic,
          locale: state.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
          // Unsupported phone languages fall back to Hindi for Indian locales, else English.
          localeResolutionCallback: (device, supported) {
            final code = device?.languageCode;
            if (supported.any((l) => l.languageCode == code)) return Locale(code!);
            return device?.countryCode == 'IN' ? const Locale('hi') : const Locale('en');
          },
          routerConfig: _router,
        ),
      ),
    );
  }
}
