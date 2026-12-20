import 'package:flutter/foundation.dart';

/// App-wide view of what the user has unlocked. Written by the premium
/// feature, read by ads and feature gates (no feature depends on another).
class Entitlements {
  final ValueNotifier<bool> premium = ValueNotifier(false);

  bool get isPremium => premium.value;

  /// Free users keep up to this many sankalps running at once.
  static const freeActiveSankalps = 3;
}
