import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

/// Pushes the latest devotional snapshot to the native home-screen widgets
/// (Android `DailyDarshanWidget` / iOS `BhaktiWidget`).
class HomeWidgetService {
  static const appGroupId = 'group.com.bhaktimarg.bhaktiMarg';
  static const androidDarshan = 'DailyDarshanWidget';
  static const androidJaap = 'JaapCounterWidget';
  static const iOSName = 'BhaktiWidget';

  /// Screen a widget tap asked for at cold start (consumed by the splash).
  String? pendingRoute;

  /// Completes with whether the native plugin answered during [init].
  final Completer<bool> _ready = Completer<bool>();

  Future<void> init() async {
    if (_ready.isCompleted) return;
    if (!_supported) return _ready.complete(false);
    try {
      await HomeWidget.setAppGroupId(appGroupId);
      pendingRoute = routeFor(await HomeWidget.initiallyLaunchedFromHomeWidget());
      _ready.complete(true);
    } catch (e) {
      debugPrint('Home widget init: $e');
      _ready.complete(false);
    }
  }

  /// Widget taps while the app is already running.
  /// Only listens once [init] has reached the native side, so platforms or
  /// hosts without the plugin never open the event channel.
  Stream<String> get taps async* {
    if (!await _ready.future) return;
    await for (final uri in HomeWidget.widgetClicked) {
      final route = routeFor(uri);
      if (route != null) yield route;
    }
  }

  /// `bhaktimarg://jaap` opens the mala; any other tap opens home.
  static String? routeFor(Uri? uri) => switch (uri?.host) {
        'jaap' => '/jaap',
        null => null,
        _ => '/home',
      };

  Future<void> updateDarshan({
    required String deityName,
    required String mantra,
    required String verse,
    required String verseSource,
    required String tithi,
  }) async {
    await _save({
      'deity_name': deityName,
      'mantra': mantra,
      'verse': verse,
      'verse_source': verseSource,
      'tithi': tithi,
    });
    await _refresh(androidDarshan);
  }

  Future<void> updateJaap({
    required int todayCount,
    required int streak,
    required String mantra,
  }) async {
    await _save({
      'jaap_today': todayCount,
      'jaap_streak': streak,
      'jaap_mantra': mantra,
    });
    await _refresh(androidJaap);
  }

  Future<void> _save(Map<String, Object> values) async {
    if (!_supported) return;
    try {
      for (final e in values.entries) {
        await HomeWidget.saveWidgetData(e.key, e.value);
      }
    } catch (e) {
      debugPrint('Home widget save: $e');
    }
  }

  Future<void> _refresh(String androidName) async {
    if (!_supported) return;
    try {
      await HomeWidget.updateWidget(androidName: androidName, iOSName: iOSName);
    } catch (e) {
      debugPrint('Home widget update: $e');
    }
  }

  bool get _supported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);
}
