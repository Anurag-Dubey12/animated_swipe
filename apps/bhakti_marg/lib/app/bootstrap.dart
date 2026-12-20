import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:material_ui/material_ui.dart';

import '../core/services/ads/ads_service.dart';
import '../core/services/home_widget_service.dart';
import '../core/services/notification_service.dart';
import '../core/services/sound_effects_service.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/premium/data/datasources/store_billing_data_source.dart';
import '../features/premium/presentation/cubit/premium_cubit.dart';
import '../features/favorites/presentation/cubit/favorites_cubit.dart';
import '../features/settings/presentation/cubit/settings_cubit.dart';
import '../firebase_options.dart';
import 'app.dart';
import 'di/injection.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final ofl = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(
      const ['Poppins', 'Yatra One', 'Tiro Devanagari Hindi', 'Noto Sans (Indic scripts)'],
      ofl,
    );
  });

  final firebaseReady = await _initFirebase();
  final backgroundAudio = await _initBackgroundAudio();
  await configureDependencies(firebaseReady: firebaseReady, backgroundAudio: backgroundAudio);

  await sl<SettingsCubit>().load();
  // Restore Bhakti Plus before ads start so paying devotees never see one.
  if (!kIsWeb) sl<StoreBillingDataSource>().start();
  sl<PremiumCubit>();
  unawaited(sl<AuthCubit>().start().then((_) => sl<FavoritesCubit>().load()));
  unawaited(sl<SoundEffectsService>().preload());
  unawaited(sl<NotificationService>().init());
  unawaited(sl<HomeWidgetService>().init());

  runApp(const BhaktiApp());

  // Consent + ads after the first frame so startup stays instant.
  WidgetsBinding.instance.addPostFrameCallback((_) => sl<AdsService>().init());
}

Future<bool> _initFirebase() async {
  try {
    final options = DefaultFirebaseOptions.currentPlatform;
    if (options != null) {
      await Firebase.initializeApp(options: options);
    } else {
      // Works when native config files (google-services.json /
      // GoogleService-Info.plist) are present; throws otherwise.
      await Firebase.initializeApp();
    }
    return true;
  } catch (e) {
    debugPrint('Firebase not configured, running offline: $e');
    return false;
  }
}

Future<bool> _initBackgroundAudio() async {
  if (kIsWeb) return false;
  try {
    await JustAudioBackground.init(
      androidNotificationChannelId: 'com.bhaktimarg.audio',
      androidNotificationChannelName: 'Aarti & mantra playback',
      androidNotificationOngoing: true,
    );
    return true;
  } catch (e) {
    debugPrint('Background audio unavailable: $e');
    return false;
  }
}
