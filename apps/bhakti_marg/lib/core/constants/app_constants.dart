abstract final class AppConstants {
  static const appName = 'Bhakti Marg';
  static const appTagline = 'Your daily path of devotion';
  static const androidPackage = 'com.bhaktimarg.bhakti_marg';
  static const playStoreUrl = 'https://play.google.com/store/apps/details?id=$androidPackage';
  static const malaBeads = 108;
  static const defaultJaapTarget = 108;
  static const jaapTargets = [11, 21, 51, 108, 216, 540, 1008];
}

/// Store product ids for Bhakti Plus. Create these in Play Console
/// (one-time product + subscription) and App Store Connect.
abstract final class PremiumProducts {
  static const lifetime = 'bhakti_plus_lifetime';
  static const yearly = 'bhakti_plus_yearly';
  static const all = {lifetime, yearly};
}

/// Firestore collection names. Content collections are public read-only,
/// user collections live under `users/{uid}/...`.
abstract final class Collections {
  static const deities = 'deities';
  static const prayers = 'prayers';
  static const festivals = 'festivals';
  static const verses = 'verses';
  static const jaapMantras = 'jaap_mantras';
  static const users = 'users';
  static const jaapSessions = 'jaap_sessions';
  static const pujaRecords = 'puja_records';
  static const favorites = 'favorites';
}

abstract final class AudioAssets {
  static const bell = 'assets/audio/bell.wav';
  static const shankh = 'assets/audio/shankh.wav';
  static const beadTick = 'assets/audio/bead_tick.wav';
  static const malaComplete = 'assets/audio/mala_complete.wav';
  static const omDrone = 'assets/audio/om_drone.wav';
  static const templeAmbience = 'assets/audio/temple_ambience.wav';
}
