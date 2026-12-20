import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/puja_offering.dart';

extension PujaOfferingL10n on PujaOffering {
  String localized(AppLocalizations l) => switch (this) {
        PujaOffering.jal => l.water,
        PujaOffering.tilak => l.tilak,
        PujaOffering.pushp => l.offerFlowers,
        PujaOffering.dhoop => l.incense,
        PujaOffering.deep => l.lightDiya,
        PujaOffering.naivedya => l.prasad,
        PujaOffering.ghanti => l.bell,
        PujaOffering.shankh => l.shankh,
        PujaOffering.aarti => l.aarti,
      };
}
