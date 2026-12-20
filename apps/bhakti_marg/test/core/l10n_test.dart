import 'package:bhakti_marg/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('all 11 languages load and translate key strings', () async {
    expect(AppLocalizations.languages, hasLength(11));
    for (final lang in AppLocalizations.languages) {
      final l = await AppLocalizations.delegate.load(Locale(lang.code));
      expect(l.languageCode, lang.code);
      for (final s in [l.navHome, l.naamJaap, l.sankalp, l.likhitJaap, l.tirtha, l.markRecited, l.bhaktiPlus]) {
        expect(s.trim(), isNotEmpty);
      }
      expect(l.recitedTimes(3), contains('3'));
      expect(l.inDays(12), contains('12'));
    }
  });

  test('non-English languages are actually translated', () async {
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    for (final code in ['hi', 'mr', 'pa', 'gu', 'bn', 'ta', 'te', 'kn', 'ml', 'or']) {
      final l = await AppLocalizations.delegate.load(Locale(code));
      expect(l.navHome, isNot(en.navHome), reason: code);
      expect(l.festivals, isNot(en.festivals), reason: code);
    }
  });

  test('unknown locale falls back to English strings', () {
    final l = AppLocalizations(const Locale('fr'));
    expect(l.languageCode, 'en');
    expect(l.navHome, isNotEmpty);
  });
}
