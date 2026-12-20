import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';

/// Owns the AdMob lifecycle: UMP consent, SDK init, and a preloaded
/// interstitial + rewarded ad. Ads are kept out of devotional moments:
/// interstitials only appear at natural break points and are frequency-capped.
class AdsService {
  bool _initialized = false;
  bool _canRequest = false;
  /// Rewarded 24-hour break from ads.
  bool adFree = false;
  /// Bhakti Plus members never see ads.
  bool premium = false;
  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;
  DateTime? _lastInterstitial;
  int _breaks = 0;

  bool get active => AdConfig.adsEnabled && AdConfig.supportedPlatform && !adFree && !premium && _canRequest;

  Future<void> init() async {
    if (_initialized || !AdConfig.adsEnabled || !AdConfig.supportedPlatform) return;
    _initialized = true;
    try {
      await _gatherConsent();
      _canRequest = await ConsentInformation.instance.canRequestAds();
      if (!_canRequest) return;
      await MobileAds.instance.initialize();
      _loadInterstitial();
      _loadRewarded();
    } catch (e) {
      debugPrint('Ads init failed: $e');
    }
  }

  Future<void> _gatherConsent() {
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((error) {
          if (error != null) debugPrint('Consent form: ${error.message}');
        });
        if (!done.isCompleted) done.complete();
      },
      (error) {
        debugPrint('Consent info: ${error.message}');
        if (!done.isCompleted) done.complete();
      },
    );
    return done.future.timeout(const Duration(seconds: 8), onTimeout: () {});
  }

  /// Whether the "Privacy options" entry must be shown in settings (GDPR).
  Future<bool> privacyOptionsRequired() async {
    if (!AdConfig.supportedPlatform) return false;
    try {
      final status = await ConsentInformation.instance.getPrivacyOptionsRequirementStatus();
      return status == PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  Future<void> showPrivacyOptions() async {
    await ConsentForm.showPrivacyOptionsForm((error) {
      if (error != null) debugPrint('Privacy options: ${error.message}');
    });
  }

  void _loadInterstitial() {
    if (!active) return;
    InterstitialAd.load(
      adUnitId: AdConfig.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (e) => debugPrint('Interstitial failed: ${e.message}'),
      ),
    );
  }

  void _loadRewarded() {
    if (!active) return;
    RewardedAd.load(
      adUnitId: AdConfig.rewarded,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewarded = ad,
        onAdFailedToLoad: (e) => debugPrint('Rewarded failed: ${e.message}'),
      ),
    );
  }

  /// Call at a natural break (puja completed, mala finished, ...).
  /// Shows an interstitial only if the cap and cooldown allow it.
  Future<void> onNaturalBreak() async {
    if (!active) return;
    _breaks++;
    final last = _lastInterstitial;
    final cooled = last == null || DateTime.now().difference(last) > AdConfig.interstitialCooldown;
    final ad = _interstitial;
    if (ad == null || !cooled || _breaks < AdConfig.interstitialEveryNBreaks) return;
    _breaks = 0;
    _interstitial = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _loadInterstitial();
      },
    );
    _lastInterstitial = DateTime.now();
    await ad.show();
  }

  bool get rewardedReady => active && _rewarded != null;

  /// Shows a rewarded ad. Completes with `true` if the user earned the reward.
  Future<bool> showRewarded() async {
    final ad = _rewarded;
    if (!active || ad == null) return false;
    _rewarded = null;
    final earned = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _loadRewarded();
        if (!earned.isCompleted) earned.complete(false);
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _loadRewarded();
        if (!earned.isCompleted) earned.complete(false);
      },
    );
    await ad.show(onUserEarnedReward: (_, _) {
      if (!earned.isCompleted) earned.complete(true);
    });
    return earned.future;
  }
}
