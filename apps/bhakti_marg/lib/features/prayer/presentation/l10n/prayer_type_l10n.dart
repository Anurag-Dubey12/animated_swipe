import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/prayer.dart';

extension PrayerTypeL10n on PrayerType {
  String localized(AppLocalizations l) => switch (this) {
        PrayerType.aarti => l.aarti,
        PrayerType.chalisa => l.chalisa,
        PrayerType.mantra => l.mantra,
        PrayerType.stotra => l.stotra,
        PrayerType.bhajan => l.bhajan,
        PrayerType.gurbani => l.gurbani,
        PrayerType.meditation => l.meditation,
      };
}
