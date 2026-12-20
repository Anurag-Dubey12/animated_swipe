import 'package:flutter/foundation.dart';

/// AdMob unit ids. The defaults are Google's official TEST ids, which are
/// safe to use in development. Replace them with your own ids from the
/// AdMob console (and the app ids in AndroidManifest.xml / Info.plist)
/// before releasing. They can also be passed at build time:
///   flutter build appbundle --dart-define=ADMOB_BANNER_ANDROID=ca-app-pub-xxx/yyy
abstract final class AdConfig {
  /// Master switch, e.g. `--dart-define=ADS_ENABLED=false` for an ad-free build.
  static const adsEnabled = bool.fromEnvironment('ADS_ENABLED', defaultValue: true);

  /// Minimum gap between two interstitials.
  static const interstitialCooldown = Duration(minutes: 4);

  /// Interstitials are only considered after this many natural break points
  /// (completed puja, finished mala, ...). Never shown mid-prayer.
  static const interstitialEveryNBreaks = 3;

  static String get banner => _pick(
        const String.fromEnvironment('ADMOB_BANNER_ANDROID', defaultValue: 'ca-app-pub-3940256099942544/9214589741'),
        const String.fromEnvironment('ADMOB_BANNER_IOS', defaultValue: 'ca-app-pub-3940256099942544/2435281174'),
      );

  static String get interstitial => _pick(
        const String.fromEnvironment('ADMOB_INTERSTITIAL_ANDROID', defaultValue: 'ca-app-pub-3940256099942544/1033173712'),
        const String.fromEnvironment('ADMOB_INTERSTITIAL_IOS', defaultValue: 'ca-app-pub-3940256099942544/4411468910'),
      );

  static String get rewarded => _pick(
        const String.fromEnvironment('ADMOB_REWARDED_ANDROID', defaultValue: 'ca-app-pub-3940256099942544/5224354917'),
        const String.fromEnvironment('ADMOB_REWARDED_IOS', defaultValue: 'ca-app-pub-3940256099942544/1712485313'),
      );

  static bool get supportedPlatform =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  static String _pick(String android, String ios) =>
      defaultTargetPlatform == TargetPlatform.iOS ? ios : android;
}
