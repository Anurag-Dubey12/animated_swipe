import 'package:bhakti_marg/core/services/home_widget_service.dart';
import 'package:bhakti_marg/features/festivals/domain/entities/festival.dart';
import 'package:bhakti_marg/features/likhit_jaap/data/datasources/likhit_local_data_source.dart';
import 'package:bhakti_marg/features/likhit_jaap/data/repositories/likhit_repository_impl.dart';
import 'package:bhakti_marg/features/likhit_jaap/domain/entities/likhit_naam.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  test('likhit jaap counts names, days and completed pages', () async {
    final repo = LikhitRepositoryImpl(LikhitLocalDataSourceImpl(await memoryStore()));
    final day = DateTime(2027, 1, 1);
    for (var i = 0; i < LikhitNaam.perPage; i++) {
      await repo.write(naamId: 'ram', day: day);
    }
    final stats = (await repo.write(naamId: 'radhe', day: day)).getOrElse((_) => const LikhitStats());
    expect(stats.totalFor('ram'), 108);
    expect(stats.grandTotal, 109);
    expect(stats.pages, 1);
    expect(stats.on('2027-01-01'), 109);
  });

  group('festival relevance', () {
    Festival fest(List<String> regions) =>
        Festival(id: 'f', name: 'F', nameHi: 'एफ', date: DateTime(2027), description: '', regions: regions, names: const {'pa': 'ਐਫ'});

    test('pan-Indian festivals are for everyone', () {
      for (final l in ['hi', 'ta', 'pa', 'xx']) {
        expect(fest(const []).isRelevantFor(l), isTrue);
      }
    });

    test('regional festivals follow language and Ishta regions', () {
      final baisakhi = fest(const ['punjab']);
      expect(baisakhi.isRelevantFor('pa'), isTrue);
      expect(baisakhi.isRelevantFor('ta'), isFalse);
      expect(baisakhi.isRelevantFor('ta', extraRegions: const ['punjab']), isTrue);
      expect(baisakhi.isRelevantFor('en'), isTrue);
    });

    test('local name falls back to Hindi, English for en', () {
      expect(fest(const []).localName('pa'), 'ਐਫ');
      expect(fest(const []).localName('mr'), 'एफ');
      expect(fest(const []).localName('en'), 'F');
    });
  });

  test('home-screen widget taps route to the right screen', () {
    expect(HomeWidgetService.routeFor(Uri.parse('bhaktimarg://jaap')), '/jaap');
    expect(HomeWidgetService.routeFor(Uri.parse('bhaktimarg://darshan')), '/home');
    expect(HomeWidgetService.routeFor(null), isNull);
  });
}
