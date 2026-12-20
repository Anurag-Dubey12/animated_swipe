part of 'settings_cubit.dart';

class SettingsState extends Equatable {
  const SettingsState({this.settings = const AppSettings(), this.loaded = false});
  final AppSettings settings;
  final bool loaded;

  DivinePalette get palette => DivinePalette.of(settings.ishtaDeityId);

  ThemeMode get themeMode => switch (settings.themeMode) {
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
        AppThemeMode.system => ThemeMode.system,
      };

  @override
  List<Object?> get props => [settings, loaded];
}
