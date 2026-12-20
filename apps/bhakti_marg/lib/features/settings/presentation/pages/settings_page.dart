import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/ads/ads_service.dart';
import '../../../../core/theme/divine_colors.dart';
import '../../../../core/theme/divine_palette.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/divine_background.dart';
import '../../../../core/widgets/language_picker.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../panchang/domain/entities/panchang.dart';
import '../../../premium/presentation/cubit/premium_cubit.dart';
import '../../domain/entities/app_settings.dart';
import '../cubit/settings_cubit.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    final s = context.watch<SettingsCubit>().state.settings;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.settings)),
      body: DivineBackground(
        showMandala: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
          children: [
            SectionHeader(title: context.l10n.language),
            DivineCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.languageSubtitle, style: context.text.bodySmall),
                  const SizedBox(height: 12),
                  const LanguageGrid(shrinkWrap: true),
                ],
              ),
            ),
            SectionHeader(title: context.l10n.theme),
            DivineCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.themeFollows, style: context.text.bodySmall),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final p in DivinePalette.all.values)
                        Tooltip(
                          message: p.name,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () {
                              if (DivinePalette.premiumIds.contains(p.id) && !context.read<PremiumCubit>().state.isPremium) {
                                context.push(Routes.premium);
                                return;
                              }
                              cubit.setIshtaDeity(p.id);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(colors: [p.primary, p.secondary]),
                                border: Border.all(color: (s.ishtaDeityId ?? 'default') == p.id ? context.colors.onSurface : Colors.transparent, width: 3),
                              ),
                              child: DivinePalette.premiumIds.contains(p.id) && !context.select((PremiumCubit c) => c.state.isPremium)
                                  ? const Icon(Icons.lock_rounded, size: 18, color: Colors.white)
                                  : null,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SegmentedButton<AppThemeMode>(
                    segments: [
                      ButtonSegment(value: AppThemeMode.system, icon: const Icon(Icons.brightness_auto_rounded), label: Text(context.l10n.auto)),
                      ButtonSegment(value: AppThemeMode.light, icon: const Icon(Icons.light_mode_rounded), label: Text(context.l10n.light)),
                      ButtonSegment(value: AppThemeMode.dark, icon: const Icon(Icons.dark_mode_rounded), label: Text(context.l10n.dark)),
                    ],
                    selected: {s.themeMode},
                    onSelectionChanged: (v) => cubit.setThemeMode(v.first),
                  ),
                ],
              ),
            ),
            SectionHeader(title: context.l10n.reminders),
            DivineCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _ReminderTile(
                    title: 'Morning puja',
                    setting: s.morningReminder,
                    onChanged: (r) async {
                      final ok = await cubit.setMorningReminder(r);
                      if (!ok && context.mounted) _denied(context);
                    },
                  ),
                  const Divider(height: 1),
                  _ReminderTile(
                    title: 'Sandhya aarti',
                    setting: s.eveningReminder,
                    onChanged: (r) async {
                      final ok = await cubit.setEveningReminder(r);
                      if (!ok && context.mounted) _denied(context);
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Ekadashi, Purnima & festival alerts'),
                    subtitle: const Text('The evening before'),
                    value: s.vratReminders,
                    onChanged: (v) {
                      cubit.setVratReminders(v);
                      if (v) context.push(Routes.festivals);
                    },
                  ),
                ],
              ),
            ),
            const SectionHeader(title: 'Practice'),
            DivineCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SwitchListTile(title: const Text('Sounds'), subtitle: const Text('Bells, conch and mala clicks'), value: s.soundEnabled, onChanged: cubit.setSound),
                  SwitchListTile(title: const Text('Haptic feedback'), value: s.hapticsEnabled, onChanged: cubit.setHaptics),
                  SwitchListTile(title: const Text('Keep screen on during jaap'), value: s.keepScreenOnDuringJaap, onChanged: cubit.setKeepScreenOn),
                  ListTile(
                    title: const Text('Default jaap target'),
                    trailing: DropdownButton<int>(
                      value: s.defaultJaapTarget,
                      underline: const SizedBox.shrink(),
                      items: [for (final t in AppConstants.jaapTargets) DropdownMenuItem(value: t, child: Text('$t'))],
                      onChanged: (v) => v == null ? null : cubit.setJaapTarget(v),
                    ),
                  ),
                  ListTile(
                    title: const Text('Panchang city'),
                    trailing: DropdownButton<String>(
                      value: s.locationName,
                      underline: const SizedBox.shrink(),
                      items: [for (final l in PanchangLocation.presets) DropdownMenuItem(value: l.name, child: Text(l.name))],
                      onChanged: (v) => v == null ? null : cubit.setLocation(v),
                    ),
                  ),
                  ListTile(
                    title: const Text('Lyrics text size'),
                    subtitle: Slider(value: s.lyricsScale, min: 0.8, max: 1.8, divisions: 10, label: '${(s.lyricsScale * 100).round()}%', onChanged: cubit.setLyricsScale),
                  ),
                ],
              ),
            ),
            const SectionHeader(title: 'Account & privacy'),
            DivineCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  BlocBuilder<AuthCubit, AuthState>(
                    builder: (context, a) => ListTile(
                      leading: const Icon(Icons.account_circle_outlined),
                      title: Text(a.user == null || a.user!.isGuest ? 'Sign in / create account' : 'Signed in as ${a.user!.email}'),
                      trailing: a.user != null && !a.user!.isGuest
                          ? TextButton(onPressed: context.read<AuthCubit>().signOut, child: const Text('Sign out'))
                          : const Icon(Icons.chevron_right_rounded),
                      onTap: a.user == null || a.user!.isGuest ? () => context.push(Routes.login) : null,
                    ),
                  ),
                  FutureBuilder<bool>(
                    future: sl<AdsService>().privacyOptionsRequired(),
                    builder: (context, snap) => snap.data == true
                        ? ListTile(
                            leading: const Icon(Icons.privacy_tip_outlined),
                            title: const Text('Ad privacy options'),
                            onTap: sl<AdsService>().showPrivacyOptions,
                          )
                        : const SizedBox.shrink(),
                  ),
                  ListTile(
                    leading: const Icon(Icons.restart_alt_rounded),
                    title: const Text('Replay onboarding'),
                    onTap: () => context.go(Routes.onboarding),
                  ),
                  AboutListTile(
                    icon: const Icon(Icons.info_outline_rounded),
                    applicationName: AppConstants.appName,
                    applicationVersion: '1.0.0',
                    applicationLegalese: context.l10n.aboutDisclaimer,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _denied(BuildContext context) => ScaffoldMessenger.of(context)
      .showSnackBar(const SnackBar(content: Text('Please allow notifications in system settings to receive reminders.')));
}

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({required this.title, required this.setting, required this.onChanged});
  final String title;
  final ReminderSetting setting;
  final ValueChanged<ReminderSetting> onChanged;

  @override
  Widget build(BuildContext context) {
    final time = TimeOfDay(hour: setting.hour, minute: setting.minute);
    return SwitchListTile(
      title: Text(title),
      subtitle: InkWell(
        onTap: () async {
          final picked = await showTimePicker(context: context, initialTime: time);
          if (picked != null) onChanged(setting.copyWith(hour: picked.hour, minute: picked.minute, enabled: true));
        },
        child: Text('${time.format(context)} · tap to change', style: TextStyle(color: context.colors.primary)),
      ),
      value: setting.enabled,
      onChanged: (v) => onChanged(setting.copyWith(enabled: v)),
    );
  }
}
