// UI review in code: renders the newer screens on a small phone with large
// text in several scripts. Any RenderFlex overflow or exception fails the test.
import 'dart:async';

import 'package:bhakti_marg/core/services/ads/ads_service.dart';
import 'package:bhakti_marg/core/services/entitlements.dart';
import 'package:bhakti_marg/core/services/haptics_service.dart';
import 'package:bhakti_marg/core/services/sound_effects_service.dart';
import 'package:bhakti_marg/core/storage/seed_asset_loader.dart';
import 'package:bhakti_marg/core/theme/app_theme.dart';
import 'package:bhakti_marg/core/theme/divine_palette.dart';
import 'package:bhakti_marg/core/utils/typedefs.dart';
import 'package:bhakti_marg/features/festivals/domain/entities/festival.dart';
import 'package:bhakti_marg/features/festivals/presentation/widgets/festival_card.dart';
import 'package:bhakti_marg/features/likhit_jaap/data/datasources/likhit_local_data_source.dart';
import 'package:bhakti_marg/features/likhit_jaap/data/repositories/likhit_repository_impl.dart';
import 'package:bhakti_marg/features/likhit_jaap/domain/usecases/likhit_usecases.dart';
import 'package:bhakti_marg/features/likhit_jaap/presentation/cubit/likhit_jaap_cubit.dart';
import 'package:bhakti_marg/features/likhit_jaap/presentation/pages/likhit_jaap_page.dart';
import 'package:bhakti_marg/features/premium/domain/entities/premium.dart';
import 'package:bhakti_marg/features/premium/domain/repositories/premium_repository.dart';
import 'package:bhakti_marg/features/premium/domain/usecases/premium_usecases.dart';
import 'package:bhakti_marg/features/premium/presentation/cubit/premium_cubit.dart';
import 'package:bhakti_marg/features/premium/presentation/pages/premium_page.dart';
import 'package:bhakti_marg/features/sankalp/data/datasources/sankalp_local_data_source.dart';
import 'package:bhakti_marg/features/sankalp/data/repositories/sankalp_repository_impl.dart';
import 'package:bhakti_marg/features/sankalp/domain/entities/sankalp.dart';
import 'package:bhakti_marg/features/sankalp/domain/usecases/sankalp_usecases.dart';
import 'package:bhakti_marg/features/sankalp/presentation/cubit/sankalp_cubit.dart';
import 'package:bhakti_marg/features/sankalp/presentation/pages/sankalp_page.dart';
import 'package:bhakti_marg/features/tirtha/data/datasources/tirtha_data_sources.dart';
import 'package:bhakti_marg/features/tirtha/data/repositories/tirtha_repository_impl.dart';
import 'package:bhakti_marg/features/tirtha/domain/usecases/tirtha_usecases.dart';
import 'package:bhakti_marg/features/tirtha/presentation/cubit/tirtha_cubit.dart';
import 'package:bhakti_marg/features/tirtha/presentation/pages/tirtha_page.dart';
import 'package:bhakti_marg/l10n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

class _FakePremiumRepo implements PremiumRepository {
  @override
  bool get isPremium => false;
  @override
  Stream<PurchaseEvent> get events => const Stream.empty();
  @override
  ResultFuture<List<PremiumOffer>> getOffers() async => const Right([
        PremiumOffer(productId: 'bhakti_plus_yearly', plan: PremiumPlan.yearly, price: '₹299.00', title: 'Bhakti Plus (Yearly)'),
        PremiumOffer(productId: 'bhakti_plus_lifetime', plan: PremiumPlan.lifetime, price: '₹999.00', title: 'Bhakti Plus (Lifetime)'),
      ]);
  @override
  ResultFuture<void> buy(PremiumOffer offer) async => const Right(null);
  @override
  ResultFuture<void> restore() async => const Right(null);
}

const _languages = ['en', 'hi', 'ta', 'pa', 'ml'];

Future<void> _pumpApp(WidgetTester tester, String lang, Widget child) async {
  tester.view.physicalSize = const Size(320 * 3, 640 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(DivinePalette.of('default'), Brightness.light),
    locale: Locale(lang),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
    builder: (context, c) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.3)),
      child: c!,
    ),
    home: child,
  ));
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

void main() {
  for (final lang in _languages) {
    group('[$lang]', () {
      testWidgets('Sankalp page with long vows', (tester) async {
        final repo = SankalpRepositoryImpl(SankalpLocalDataSourceImpl(await memoryStore()));
        final today = DateTime.now();
        await tester.runAsync(() async {
          await repo.save(Sankalp(
            id: 'a',
            title: 'सवा लाख महामृत्युंजय जप — श्रावण मास के लिए विशेष संकल्प',
            kind: SankalpKind.jaap,
            target: 125000,
            startDate: today,
            durationDays: 40,
            log: {Sankalp.dayKey(today): 1080},
          ));
          await repo.save(Sankalp(id: 'b', title: 'Hanuman Chalisa 108 paath', kind: SankalpKind.paath, target: 108, startDate: today, durationDays: 40));
          await repo.save(Sankalp(id: 'c', title: 'Done', kind: SankalpKind.custom, target: 1, startDate: today, durationDays: 1, log: {Sankalp.dayKey(today): 1}));
        });
        final cubit = SankalpCubit(
          getSankalps: GetSankalps(repo),
          watchSankalps: WatchSankalps(repo),
          saveSankalp: SaveSankalp(repo),
          deleteSankalp: DeleteSankalp(repo),
          entitlements: Entitlements(),
        );
        await tester.runAsync(cubit.load);
        await _pumpApp(tester, lang, BlocProvider.value(value: cubit, child: const SankalpPage()));
        expect(find.byType(SankalpPage), findsOneWidget);
        expect(tester.takeException(), isNull);
        await cubit.close();
      });

      testWidgets('Likhit jaap notebook', (tester) async {
        final repo = LikhitRepositoryImpl(LikhitLocalDataSourceImpl(await memoryStore()));
        final sankalps = SankalpRepositoryImpl(SankalpLocalDataSourceImpl(await memoryStore()));
        final cubit = LikhitJaapCubit(
          getStats: GetLikhitStats(repo),
          writeNaam: WriteNaam(repo),
          recordSankalp: RecordSankalpProgress(sankalps),
          sfx: SoundEffectsService()..enabled = false,
          haptics: HapticsService()..enabled = false,
        );
        await tester.runAsync(cubit.load);
        await _pumpApp(tester, lang, BlocProvider.value(value: cubit, child: const LikhitJaapPage()));
        expect(tester.takeException(), isNull);
        await cubit.close();
      });

      testWidgets('Tirtha yatra list', (tester) async {
        final repo = TirthaRepositoryImpl(TirthaLocalDataSourceImpl(SeedAssetLoader(), await memoryStore()));
        final cubit = TirthaCubit(getTirthas: GetTirthas(repo), getMarks: GetTirthaMarks(repo), toggleVisited: ToggleVisited(repo), toggleWishlist: ToggleWishlist(repo));
        await tester.runAsync(cubit.load);
        expect(cubit.state.tirthas, isNotEmpty);
        await _pumpApp(tester, lang, BlocProvider.value(value: cubit, child: const TirthaPage()));
        expect(tester.takeException(), isNull);
        await cubit.close();
      });

      testWidgets('Bhakti Plus paywall', (tester) async {
        final repo = _FakePremiumRepo();
        final cubit = PremiumCubit(
          repository: repo,
          getOffers: GetPremiumOffers(repo),
          buy: BuyPremium(repo),
          restore: RestorePremium(repo),
          entitlements: Entitlements(),
          ads: AdsService(),
        );
        await _pumpApp(tester, lang, BlocProvider.value(value: cubit, child: const PremiumPage()));
        await tester.scrollUntilVisible(find.textContaining('₹999.00'), 200);
        expect(find.textContaining('₹999.00'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await cubit.close();
      });

      testWidgets('Festival cards', (tester) async {
        final f = [
          Festival(
            id: 'p',
            name: 'Prakash Purab of Guru Gobind Singh Ji',
            nameHi: 'गुरु गोबिंद सिंह जयंती',
            date: DateTime.now().add(const Duration(days: 12)),
            description: 'A long description ' * 10,
            isTentative: true,
            tradition: 'sikh',
            regions: const ['punjab'],
            names: const {'pa': 'ਪ੍ਰਕਾਸ਼ ਪੁਰਬ ਗੁਰੂ ਗੋਬਿੰਦ ਸਿੰਘ ਜੀ'},
          ),
        ];
        await _pumpApp(
          tester,
          lang,
          Scaffold(
            body: ListView(children: [
              FestivalCard(festival: f.first),
              SizedBox(width: 240, child: FestivalCard(festival: f.first, compact: true)),
            ]),
          ),
        );
        expect(tester.takeException(), isNull);
      });
    });
  }
}
