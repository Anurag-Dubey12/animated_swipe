import '../../domain/entities/app_settings.dart';

abstract final class AppSettingsModel {
  static const _defaults = AppSettings();

  static Map<String, dynamic> toJson(AppSettings s) => {
        'themeMode': s.themeMode.name,
        'ishtaDeityId': s.ishtaDeityId,
        'userName': s.userName,
        'soundEnabled': s.soundEnabled,
        'hapticsEnabled': s.hapticsEnabled,
        'morningReminder': s.morningReminder.toJson(),
        'eveningReminder': s.eveningReminder.toJson(),
        'vratReminders': s.vratReminders,
        'onboardingComplete': s.onboardingComplete,
        'locationName': s.locationName,
        'lyricsScale': s.lyricsScale,
        'showTransliteration': s.showTransliteration,
        'defaultJaapTarget': s.defaultJaapTarget,
        'keepScreenOnDuringJaap': s.keepScreenOnDuringJaap,
        'adFreeUntil': s.adFreeUntil?.toIso8601String(),
        'languageCode': s.languageCode,
      };

  static AppSettings fromJson(Map<String, dynamic> j) => AppSettings(
        themeMode: AppThemeMode.values.firstWhere((m) => m.name == j['themeMode'], orElse: () => AppThemeMode.system),
        ishtaDeityId: j['ishtaDeityId'] as String?,
        userName: j['userName'] as String? ?? '',
        soundEnabled: j['soundEnabled'] as bool? ?? true,
        hapticsEnabled: j['hapticsEnabled'] as bool? ?? true,
        morningReminder: ReminderSetting.fromJson(j['morningReminder'] as Map<String, dynamic>?, _defaults.morningReminder),
        eveningReminder: ReminderSetting.fromJson(j['eveningReminder'] as Map<String, dynamic>?, _defaults.eveningReminder),
        vratReminders: j['vratReminders'] as bool? ?? false,
        onboardingComplete: j['onboardingComplete'] as bool? ?? false,
        locationName: j['locationName'] as String? ?? _defaults.locationName,
        lyricsScale: (j['lyricsScale'] as num?)?.toDouble() ?? 1.0,
        showTransliteration: j['showTransliteration'] as bool? ?? true,
        defaultJaapTarget: j['defaultJaapTarget'] as int? ?? 108,
        keepScreenOnDuringJaap: j['keepScreenOnDuringJaap'] as bool? ?? true,
        adFreeUntil: DateTime.tryParse(j['adFreeUntil'] as String? ?? ''),
        languageCode: j['languageCode'] as String? ?? '',
      );
}
