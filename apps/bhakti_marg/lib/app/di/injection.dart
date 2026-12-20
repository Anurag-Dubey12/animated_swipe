import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/data/offline_first.dart';
import '../../core/data/remote_content_client.dart';
import '../../core/data/user_scope.dart';
import '../../core/network/backend_status.dart';
import '../../core/network/network_info.dart';
import '../../core/services/ads/ads_service.dart';
import '../../core/services/haptics_service.dart';
import '../../core/services/home_widget_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/sound_effects_service.dart';
import '../../core/storage/key_value_store.dart';
import '../../core/storage/seed_asset_loader.dart';
import '../../features/audio_player/data/repositories/just_audio_player_repository.dart';
import '../../features/audio_player/domain/repositories/audio_player_repository.dart';
import '../../features/audio_player/presentation/cubit/audio_player_cubit.dart';
import '../../features/auth/data/datasources/auth_data_sources.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/auth_usecases.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/deity/data/datasources/deity_local_data_source.dart';
import '../../features/deity/data/datasources/deity_remote_data_source.dart';
import '../../features/deity/data/repositories/deity_repository_impl.dart';
import '../../features/deity/domain/repositories/deity_repository.dart';
import '../../features/deity/domain/usecases/get_deities.dart';
import '../../features/deity/domain/usecases/get_deity_by_id.dart';
import '../../features/deity/domain/usecases/get_deity_of_the_day.dart';
import '../../features/deity/presentation/cubit/deity_detail_cubit.dart';
import '../../features/deity/presentation/cubit/deity_list_cubit.dart';
import '../../features/favorites/data/datasources/favorites_data_sources.dart';
import '../../features/favorites/data/repositories/favorites_repository_impl.dart';
import '../../features/favorites/domain/repositories/favorites_repository.dart';
import '../../features/favorites/domain/usecases/favorites_usecases.dart';
import '../../features/favorites/presentation/cubit/favorites_cubit.dart';
import '../../features/festivals/data/datasources/festival_local_data_source.dart';
import '../../features/festivals/data/datasources/festival_remote_data_source.dart';
import '../../features/festivals/data/repositories/festival_repository_impl.dart';
import '../../features/festivals/domain/repositories/festival_repository.dart';
import '../../features/festivals/domain/usecases/get_upcoming_festivals.dart';
import '../../features/festivals/presentation/cubit/festivals_cubit.dart';
import '../../features/home/data/datasources/verse_data_sources.dart';
import '../../features/home/data/repositories/verse_repository_impl.dart';
import '../../features/home/domain/repositories/verse_repository.dart';
import '../../features/home/domain/usecases/get_daily_verse.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/jaap/data/datasources/jaap_local_data_source.dart';
import '../../features/jaap/data/datasources/jaap_remote_data_source.dart';
import '../../features/jaap/data/repositories/jaap_repository_impl.dart';
import '../../features/jaap/domain/repositories/jaap_repository.dart';
import '../../features/jaap/domain/usecases/jaap_usecases.dart';
import '../../features/jaap/presentation/cubit/jaap_cubit.dart';
import '../../features/jaap/presentation/cubit/jaap_history_cubit.dart';
import '../../features/onboarding/presentation/cubit/onboarding_cubit.dart';
import '../../features/panchang/data/datasources/astro_calculator.dart';
import '../../features/panchang/data/repositories/panchang_repository_impl.dart';
import '../../features/panchang/domain/repositories/panchang_repository.dart';
import '../../features/panchang/domain/usecases/get_panchang.dart';
import '../../features/panchang/domain/usecases/get_vrat_days.dart';
import '../../features/panchang/presentation/cubit/panchang_cubit.dart';
import '../../features/prayer/data/datasources/prayer_local_data_source.dart';
import '../../features/prayer/data/datasources/prayer_remote_data_source.dart';
import '../../features/prayer/data/repositories/prayer_repository_impl.dart';
import '../../features/prayer/domain/repositories/prayer_repository.dart';
import '../../features/prayer/domain/usecases/get_prayer_by_id.dart';
import '../../features/prayer/domain/usecases/get_prayers.dart';
import '../../features/prayer/domain/usecases/search_prayers.dart';
import '../../features/prayer/presentation/cubit/library_cubit.dart';
import '../../features/prayer/presentation/cubit/prayer_detail_cubit.dart';
import '../../features/profile/presentation/cubit/profile_cubit.dart';
import '../../features/puja/data/datasources/puja_data_sources.dart';
import '../../features/puja/data/repositories/puja_repository_impl.dart';
import '../../features/puja/domain/repositories/puja_repository.dart';
import '../../features/puja/domain/usecases/puja_usecases.dart';
import '../../features/puja/presentation/cubit/puja_cubit.dart';
import '../../features/settings/data/datasources/settings_local_data_source.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/domain/usecases/settings_usecases.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';

/// Service locator. Global cubits are singletons, screen cubits are factories.
final sl = GetIt.instance;

Future<void> configureDependencies({required bool firebaseReady, required bool backgroundAudio}) async {
  // ---- Core
  final prefs = await SharedPreferences.getInstance();
  sl
    ..registerSingleton(BackendStatus(firebaseReady: firebaseReady))
    ..registerSingleton(KeyValueStore(prefs))
    ..registerLazySingleton(() => SeedAssetLoader())
    ..registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(Connectivity()))
    ..registerLazySingleton(() => OfflineFirst(sl(), sl()))
    ..registerLazySingleton(() => RemoteContentClient(sl()))
    ..registerLazySingleton(() => UserScope(sl()))
    ..registerLazySingleton(SoundEffectsService.new)
    ..registerLazySingleton(HapticsService.new)
    ..registerLazySingleton(NotificationService.new)
    ..registerLazySingleton(AdsService.new)
    ..registerLazySingleton(HomeWidgetService.new);

  // ---- Settings
  sl
    ..registerLazySingleton<SettingsLocalDataSource>(() => SettingsLocalDataSourceImpl(sl()))
    ..registerLazySingleton<SettingsRepository>(() => SettingsRepositoryImpl(sl()))
    ..registerLazySingleton(() => LoadSettings(sl()))
    ..registerLazySingleton(() => SaveSettings(sl()))
    ..registerLazySingleton(() => SettingsCubit(
          loadSettings: sl(),
          saveSettings: sl(),
          sfx: sl(),
          haptics: sl(),
          notifications: sl(),
          ads: sl(),
        ));

  // ---- Auth
  sl
    ..registerLazySingleton<AuthDataSource>(
        () => firebaseReady ? FirebaseAuthDataSource(FirebaseAuth.instance) : LocalAuthDataSource(sl()))
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()))
    ..registerLazySingleton(() => WatchUser(sl()))
    ..registerLazySingleton(() => ContinueAsGuest(sl()))
    ..registerLazySingleton(() => SignInWithEmail(sl()))
    ..registerLazySingleton(() => SignUpWithEmail(sl()))
    ..registerLazySingleton(() => SendPasswordReset(sl()))
    ..registerLazySingleton(() => SignOut(sl()))
    ..registerLazySingleton(() => AuthCubit(
          watchUser: sl(),
          continueAsGuest: sl(),
          signIn: sl(),
          signUp: sl(),
          sendPasswordReset: sl(),
          signOut: sl(),
        ));

  // ---- Deity
  sl
    ..registerLazySingleton<DeityRemoteDataSource>(() => DeityRemoteDataSourceImpl(sl()))
    ..registerLazySingleton<DeityLocalDataSource>(() => DeityLocalDataSourceImpl(sl(), sl()))
    ..registerLazySingleton<DeityRepository>(() => DeityRepositoryImpl(remote: sl(), local: sl(), offlineFirst: sl()))
    ..registerLazySingleton(() => GetDeities(sl()))
    ..registerLazySingleton(() => GetDeityById(sl()))
    ..registerLazySingleton(() => GetDeityOfTheDay(sl()))
    ..registerFactory(() => DeityListCubit(sl()))
    ..registerFactory(() => DeityDetailCubit(getDeity: sl(), getPrayers: sl(), getFestivals: sl()));

  // ---- Prayer
  sl
    ..registerLazySingleton<PrayerRemoteDataSource>(() => PrayerRemoteDataSourceImpl(sl()))
    ..registerLazySingleton<PrayerLocalDataSource>(() => PrayerLocalDataSourceImpl(sl(), sl()))
    ..registerLazySingleton<PrayerRepository>(() => PrayerRepositoryImpl(remote: sl(), local: sl(), offlineFirst: sl()))
    ..registerLazySingleton(() => GetPrayers(sl()))
    ..registerLazySingleton(() => GetPrayerById(sl()))
    ..registerLazySingleton(() => SearchPrayers(sl()))
    ..registerFactory(() => LibraryCubit(sl()))
    ..registerFactory(() => PrayerDetailCubit(getPrayer: sl(), getDeity: sl()));

  // ---- Festivals & panchang
  sl
    ..registerLazySingleton<FestivalRemoteDataSource>(() => FestivalRemoteDataSourceImpl(sl()))
    ..registerLazySingleton<FestivalLocalDataSource>(() => FestivalLocalDataSourceImpl(sl(), sl()))
    ..registerLazySingleton<FestivalRepository>(() => FestivalRepositoryImpl(remote: sl(), local: sl(), offlineFirst: sl()))
    ..registerLazySingleton(() => GetUpcomingFestivals(sl()))
    ..registerLazySingleton(() => const AstroCalculator())
    ..registerLazySingleton<PanchangRepository>(() => PanchangRepositoryImpl(sl()))
    ..registerLazySingleton(() => GetPanchang(sl()))
    ..registerLazySingleton(() => GetVratDays(sl()))
    ..registerFactory(() => FestivalsCubit(getFestivals: sl(), getVratDays: sl(), notifications: sl()))
    ..registerFactory(() => PanchangCubit(sl()));

  // ---- Home
  sl
    ..registerLazySingleton<VerseRemoteDataSource>(() => VerseRemoteDataSourceImpl(sl()))
    ..registerLazySingleton<VerseLocalDataSource>(() => VerseLocalDataSourceImpl(sl(), sl()))
    ..registerLazySingleton<VerseRepository>(() => VerseRepositoryImpl(remote: sl(), local: sl(), offlineFirst: sl()))
    ..registerLazySingleton(() => GetDailyVerse(sl()))
    ..registerFactory(() => HomeCubit(
          getVerse: sl(),
          getDeities: sl(),
          getDeityOfTheDay: sl(),
          getPanchang: sl(),
          getFestivals: sl(),
          getJaapStats: sl(),
          getPujaStats: sl(),
          homeWidget: sl(),
        ));

  // ---- Jaap
  sl
    ..registerLazySingleton<JaapLocalDataSource>(() => JaapLocalDataSourceImpl(sl(), sl()))
    ..registerLazySingleton<JaapRemoteDataSource>(() => JaapRemoteDataSourceImpl(sl(), sl()))
    ..registerLazySingleton<JaapRepository>(() => JaapRepositoryImpl(local: sl(), remote: sl(), offlineFirst: sl()))
    ..registerLazySingleton(() => GetJaapMantras(sl()))
    ..registerLazySingleton(() => GetJaapHistory(sl()))
    ..registerLazySingleton(() => SaveJaapSession(sl()))
    ..registerLazySingleton(() => DeleteJaapSession(sl()))
    ..registerLazySingleton(() => GetJaapStats(sl()))
    ..registerLazySingleton(() => JaapCubit(
          getMantras: sl(),
          saveSession: sl(),
          getStats: sl(),
          sfx: sl(),
          haptics: sl(),
          ads: sl(),
          homeWidget: sl(),
        ))
    ..registerFactory(() => JaapHistoryCubit(getHistory: sl(), deleteSession: sl(), saveSession: sl()));

  // ---- Puja
  sl
    ..registerLazySingleton<PujaLocalDataSource>(() => PujaLocalDataSourceImpl(sl()))
    ..registerLazySingleton<PujaRemoteDataSource>(() => PujaRemoteDataSourceImpl(sl()))
    ..registerLazySingleton<PujaRepository>(() => PujaRepositoryImpl(local: sl(), remote: sl()))
    ..registerLazySingleton(() => CompletePuja(sl()))
    ..registerLazySingleton(() => GetPujaStats(sl()))
    ..registerFactory(() => PujaCubit(getDeity: sl(), completePuja: sl(), sfx: sl(), haptics: sl(), ads: sl()));

  // ---- Favorites, profile, audio, onboarding
  sl
    ..registerLazySingleton<FavoritesLocalDataSource>(() => FavoritesLocalDataSourceImpl(sl()))
    ..registerLazySingleton<FavoritesRemoteDataSource>(() => FavoritesRemoteDataSourceImpl(sl()))
    ..registerLazySingleton<FavoritesRepository>(() => FavoritesRepositoryImpl(local: sl(), remote: sl()))
    ..registerLazySingleton(() => GetFavorites(sl()))
    ..registerLazySingleton(() => ToggleFavorite(sl()))
    ..registerLazySingleton(() => FavoritesCubit(getFavorites: sl(), toggleFavorite: sl()))
    ..registerFactory(() => ProfileCubit(getJaapStats: sl(), getPujaStats: sl()))
    ..registerLazySingleton<AudioPlayerRepository>(() => JustAudioPlayerRepository(backgroundEnabled: backgroundAudio))
    ..registerLazySingleton(() => AudioPlayerCubit(sl()))
    ..registerFactory(OnboardingCubit.new);
}
