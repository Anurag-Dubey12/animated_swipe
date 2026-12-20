import 'package:flutter/services.dart';

class HapticsService {
  bool enabled = true;

  Future<void> tap() async {
    if (enabled) await HapticFeedback.selectionClick();
  }

  Future<void> light() async {
    if (enabled) await HapticFeedback.lightImpact();
  }

  Future<void> medium() async {
    if (enabled) await HapticFeedback.mediumImpact();
  }

  Future<void> heavy() async {
    if (enabled) await HapticFeedback.heavyImpact();
  }
}
