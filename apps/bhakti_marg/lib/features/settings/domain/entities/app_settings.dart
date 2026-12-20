import 'package:equatable/equatable.dart';

enum AppThemeMode { system, light, dark }

class ReminderSetting extends Equatable {
  const ReminderSetting({required this.enabled, required this.hour, required this.minute});
  final bool enabled;
  final int hour;
  final int minute;

  ReminderSetting copyWith({bool? enabled, int? hour, int? minute}) =>
      ReminderSetting(enabled: enabled ?? this.enabled, hour: hour ?? this.hour, minute: minute ?? this.minute);

  Map<String, dynamic> toJson() => {'enabled': enabled, 'hour': hour, 'minute': minute};
  factory ReminderSetting.fromJson(Map<String, dynamic>? j, ReminderSetting fallback) => j == null
      ? fallback
      : ReminderSetting(
          enabled: j['enabled'] as bool? ?? fallback.enabled,
          hour: j['hour'] as int? ?? fallback.hour,
          minute: j['minute'] as int? ?? fallback.minute,
        );

  @override
  List<Object?> get props => [enabled, hour, minute];
}

class AppSettings extends Equatable {
  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.ishtaDeityId,
    this.userName = '',
    this.soundEnabled = true,
    this.hapticsEnabled = true,
    this.morningReminder = const ReminderSetting(enabled: false, hour: 6, minute: 30),
    this.eveningReminder = const ReminderSetting(enabled: false, hour: 19, minute: 0),
    this.vratReminders = false,
    this.onboardingComplete = false,
    this.locationName = 'New Delhi',
    this.lyricsScale = 1.0,
    this.showTransliteration = true,
    this.defaultJaapTarget = 108,
    this.keepScreenOnDuringJaap = true,
    this.adFreeUntil,
    this.languageCode = '',
  });

  final AppThemeMode themeMode;
  /// The user's chosen deity; drives the app's colour theme.
  final String? ishtaDeityId;
  final String userName;
  final bool soundEnabled;
  final bool hapticsEnabled;
  final ReminderSetting morningReminder;
  final ReminderSetting eveningReminder;
  final bool vratReminders;
  final bool onboardingComplete;
  final String locationName;
  final double lyricsScale;
  final bool showTransliteration;
  final int defaultJaapTarget;
  final bool keepScreenOnDuringJaap;
  /// Set when the user watches a rewarded ad for an ad-free day.
  final DateTime? adFreeUntil;
  /// UI language ('hi', 'pa', 'ta'…); empty follows the phone language.
  final String languageCode;

  bool isAdFree(DateTime now) => adFreeUntil != null && now.isBefore(adFreeUntil!);

  AppSettings copyWith({
    AppThemeMode? themeMode,
    String? ishtaDeityId,
    String? userName,
    bool? soundEnabled,
    bool? hapticsEnabled,
    ReminderSetting? morningReminder,
    ReminderSetting? eveningReminder,
    bool? vratReminders,
    bool? onboardingComplete,
    String? locationName,
    double? lyricsScale,
    bool? showTransliteration,
    int? defaultJaapTarget,
    bool? keepScreenOnDuringJaap,
    DateTime? adFreeUntil,
    String? languageCode,
  }) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        ishtaDeityId: ishtaDeityId ?? this.ishtaDeityId,
        userName: userName ?? this.userName,
        soundEnabled: soundEnabled ?? this.soundEnabled,
        hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
        morningReminder: morningReminder ?? this.morningReminder,
        eveningReminder: eveningReminder ?? this.eveningReminder,
        vratReminders: vratReminders ?? this.vratReminders,
        onboardingComplete: onboardingComplete ?? this.onboardingComplete,
        locationName: locationName ?? this.locationName,
        lyricsScale: lyricsScale ?? this.lyricsScale,
        showTransliteration: showTransliteration ?? this.showTransliteration,
        defaultJaapTarget: defaultJaapTarget ?? this.defaultJaapTarget,
        keepScreenOnDuringJaap: keepScreenOnDuringJaap ?? this.keepScreenOnDuringJaap,
        adFreeUntil: adFreeUntil ?? this.adFreeUntil,
        languageCode: languageCode ?? this.languageCode,
      );

  @override
  List<Object?> get props => [
        themeMode, ishtaDeityId, userName, soundEnabled, hapticsEnabled, morningReminder, eveningReminder,
        vratReminders, onboardingComplete, locationName, lyricsScale, showTransliteration, defaultJaapTarget,
        keepScreenOnDuringJaap, adFreeUntil, languageCode,
      ];
}
