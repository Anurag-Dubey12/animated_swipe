part of 'settings_cubit.dart';

class SettingsState extends Equatable {
  const SettingsState({this.settings = const AppSettings(), this.loaded = false});
  final AppSettings settings;
  final bool loaded;

  DivinePalette get palette => DivinePalette.of(settings.ishtaDeityId);

  /// Null follows the device language.
  Locale? get locale => settings.languageCode.isEmpty ? null : Locale(settings.languageCode);

  /// The language actually in use (chosen, else the phone's).
  String get languageCode =>
      settings.languageCode.isNotEmpty ? settings.languageCode : PlatformDispatcher.instance.locale.languageCode;

  ThemeMode get themeMode => switch (settings.themeMode) {
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
        AppThemeMode.system => ThemeMode.system,
      };

  @override
  List<Object?> get props => [settings, loaded];
}
