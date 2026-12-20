import 'dart:ui' show PlatformDispatcher;

import 'package:clock/clock.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' show Locale, ThemeMode;

import '../../../../core/services/ads/ads_service.dart';
import '../../../../core/services/haptics_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/services/sound_effects_service.dart';
import '../../../../core/theme/divine_palette.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/usecases/settings_usecases.dart';

part 'settings_state.dart';

/// App-wide preferences. Also the source of the deity-driven theme.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({
    required LoadSettings loadSettings,
    required SaveSettings saveSettings,
    required SoundEffectsService sfx,
    required HapticsService haptics,
    required NotificationService notifications,
    required AdsService ads,
  })  : _load = loadSettings,
        _save = saveSettings,
        _sfx = sfx,
        _haptics = haptics,
        _notifications = notifications,
        _ads = ads,
        super(const SettingsState());

  final LoadSettings _load;
  final SaveSettings _save;
  final SoundEffectsService _sfx;
  final HapticsService _haptics;
  final NotificationService _notifications;
  final AdsService _ads;

  AppSettings get settings => state.settings;

  Future<void> load() async {
    final result = await _load(const NoParams());
    final s = result.getOrElse((_) => const AppSettings());
    _applySideEffects(s);
    emit(SettingsState(settings: s, loaded: true));
  }

  Future<void> update(AppSettings Function(AppSettings s) change) async {
    final next = change(state.settings);
    if (next == state.settings) return;
    _applySideEffects(next);
    emit(SettingsState(settings: next, loaded: true));
    await _save(next);
  }

  Future<void> setThemeMode(AppThemeMode mode) => update((s) => s.copyWith(themeMode: mode));
  Future<void> setIshtaDeity(String id) => update((s) => s.copyWith(ishtaDeityId: id));
  Future<void> setLanguage(String code) => update((s) => s.copyWith(languageCode: code));
  Future<void> setSound(bool v) => update((s) => s.copyWith(soundEnabled: v));
  Future<void> setHaptics(bool v) => update((s) => s.copyWith(hapticsEnabled: v));
  Future<void> setLocation(String name) => update((s) => s.copyWith(locationName: name));
  Future<void> setLyricsScale(double v) => update((s) => s.copyWith(lyricsScale: v.clamp(0.8, 1.8)));
  Future<void> setTransliteration(bool v) => update((s) => s.copyWith(showTransliteration: v));
  Future<void> setJaapTarget(int v) => update((s) => s.copyWith(defaultJaapTarget: v));
  Future<void> setKeepScreenOn(bool v) => update((s) => s.copyWith(keepScreenOnDuringJaap: v));
  Future<void> setUserName(String v) => update((s) => s.copyWith(userName: v.trim()));

  Future<void> completeOnboarding({required String name, required String ishtaId, required bool reminders}) async {
    await update((s) => s.copyWith(userName: name.trim(), ishtaDeityId: ishtaId, onboardingComplete: true));
    if (reminders) {
      await setMorningReminder(state.settings.morningReminder.copyWith(enabled: true));
      await setEveningReminder(state.settings.eveningReminder.copyWith(enabled: true));
    }
  }

  Future<bool> setMorningReminder(ReminderSetting r) async {
    if (r.enabled && !await _notifications.requestPermission()) return false;
    await update((s) => s.copyWith(morningReminder: r));
    if (r.enabled) {
      await _notifications.scheduleDaily(
        id: NotificationService.morningPujaId,
        hour: r.hour,
        minute: r.minute,
        title: '🙏 Time for your morning puja',
        body: 'Begin the day with a diya, a prayer and a few minutes of naam jaap.',
      );
    } else {
      await _notifications.cancel(NotificationService.morningPujaId);
    }
    return true;
  }

  Future<bool> setEveningReminder(ReminderSetting r) async {
    if (r.enabled && !await _notifications.requestPermission()) return false;
    await update((s) => s.copyWith(eveningReminder: r));
    if (r.enabled) {
      await _notifications.scheduleDaily(
        id: NotificationService.eveningAartiId,
        hour: r.hour,
        minute: r.minute,
        title: '🪔 Sandhya aarti',
        body: 'Light a lamp and sing the evening aarti with your family.',
      );
    } else {
      await _notifications.cancel(NotificationService.eveningAartiId);
    }
    return true;
  }

  Future<void> setVratReminders(bool v) async {
    if (v && !await _notifications.requestPermission()) return;
    await update((s) => s.copyWith(vratReminders: v));
    if (!v) await _notifications.cancelRange(NotificationService.vratBaseId, 40);
  }

  /// Reward for watching a rewarded ad: 24 hours without banners/interstitials.
  Future<void> grantAdFreeDay() => update((s) => s.copyWith(adFreeUntil: clock.now().add(const Duration(hours: 24))));

  void _applySideEffects(AppSettings s) {
    _sfx.enabled = s.soundEnabled;
    _haptics.enabled = s.hapticsEnabled;
    _ads.adFree = s.isAdFree(clock.now());
  }
}
