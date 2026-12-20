// Shared end-to-end journey of the real app (real DI graph, offline mode):
// boots past the splash, then visits every tab and the main flows on a small
// phone with large text, in several languages. Fails on any exception or
// layout overflow.
import 'dart:convert';

import 'package:bhakti_marg/app/app.dart';
import 'package:bhakti_marg/app/di/injection.dart';
import 'package:bhakti_marg/app/router/app_router.dart';
import 'package:bhakti_marg/app/router/routes.dart';
import 'package:bhakti_marg/features/prayer/presentation/pages/prayer_detail_page.dart';
import 'package:bhakti_marg/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _settle(WidgetTester tester, [int frames = 10]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// Boots the real app in [lang] with [ishta] as Ishta Devta and walks every
/// screen. Each language runs in its own test file (own isolate) so state can
/// never leak between journeys.
void devoteeJourney(String lang, String ishta, String prayer) {
  testWidgets('[$lang] devotee journey through every screen', (tester) async {
    tester.view.physicalSize = const Size(360 * 3, 690 * 3);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 1.2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    SharedPreferences.setMockInitialValues({
      'settings.v1': jsonEncode({'onboardingComplete': true, 'languageCode': lang, 'ishtaDeityId': ishta, 'userName': 'Bhakt'}),
    });
    await tester.runAsync(() async {
      await sl.reset();
      await configureDependencies(firebaseReady: false, backgroundAudio: false);
      await sl<SettingsCubit>().load();
    });

    await tester.pumpWidget(const BhaktiApp());
    await tester.pump(const Duration(milliseconds: 2600)); // splash
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await _settle(tester);

    final router = GoRouter.of(AppRouter.rootKey.currentContext!);
    final visits = [
      Routes.home,
      Routes.deities,
      Routes.jaap,
      Routes.library,
      Routes.profile,
      Routes.sankalp,
      Routes.likhitJaap,
      Routes.tirtha,
      Routes.festivals,
      Routes.panchang,
      Routes.settings,
      Routes.premium,
      Routes.pujaGuide,
      Routes.deity(ishta),
      Routes.jaapHistory,
      Routes.prayer(prayer),
      if (ishta != 'waheguru') Routes.puja(ishta == 'murugan' ? 'kartikeya' : ishta),
      Routes.favorites,
      Routes.login,
      Routes.onboarding,
      Routes.home,
    ];
    for (final route in visits) {
      router.go(route);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await _settle(tester, 6);
      expect(tester.takeException(), isNull, reason: 'while on $route');
      if (route == Routes.prayer(prayer)) {
        // Paath tracking: reciting once updates today's count.
        final mark = find.byIcon(Icons.check_circle_outline_rounded);
        for (var i = 0; i < 30 && mark.evaluate().isEmpty; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
          await tester.drag(find.byType(PrayerDetailPage), const Offset(0, -400), warnIfMissed: false);
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.ensureVisible(mark);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(mark);
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
        await _settle(tester, 4);
        expect(find.textContaining('🙏'), findsWidgets);
        expect(tester.takeException(), isNull, reason: 'after marking recited');
      }
    }
  });
}
