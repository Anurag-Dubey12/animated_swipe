import 'package:bhakti_marg/core/services/entitlements.dart';
import 'package:bhakti_marg/features/sankalp/data/datasources/sankalp_local_data_source.dart';
import 'package:bhakti_marg/features/sankalp/data/repositories/sankalp_repository_impl.dart';
import 'package:bhakti_marg/features/sankalp/domain/entities/sankalp.dart';
import 'package:bhakti_marg/features/sankalp/domain/usecases/sankalp_usecases.dart';
import 'package:bhakti_marg/features/sankalp/presentation/cubit/sankalp_cubit.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  final start = DateTime(2027, 1, 1);
  Sankalp vow({int target = 100, int days = 10, String ref = '', SankalpKind kind = SankalpKind.jaap}) =>
      Sankalp(id: 'v', title: 'Vow', kind: kind, target: target, startDate: start, durationDays: days, refId: ref);

  group('Sankalp entity', () {
    test('progress, pace and completion', () {
      var s = vow();
      expect(s.todayGoal(start), 10);
      s = s.addProgress(start, 30);
      expect(s.progress, 30);
      expect(s.fraction, closeTo(0.3, 1e-9));
      // Day 2: 70 left over 9 days -> 8 a day.
      expect(s.todayGoal(DateTime(2027, 1, 2)), 8);
      expect(s.daysLeft(DateTime(2027, 1, 2)), 9);
      s = s.addProgress(DateTime(2027, 1, 2), 70);
      expect(s.isComplete, isTrue);
      expect(s.isActive(DateTime(2027, 1, 3)), isFalse);
    });

    test('expires after the last day if unfinished', () {
      final s = vow(days: 3);
      expect(s.endDate, DateTime(2027, 1, 3));
      expect(s.isActive(DateTime(2027, 1, 3)), isTrue);
      expect(s.isExpired(DateTime(2027, 1, 4)), isTrue);
    });

    test('progress never goes below zero for a day', () {
      expect(vow().addProgress(start, -5).progress, 0);
    });

    test('empty refId matches any item of its kind only', () {
      expect(vow().matches(SankalpKind.jaap, 'om-namah-shivaya'), isTrue);
      expect(vow(ref: 'ram').matches(SankalpKind.jaap, 'om'), isFalse);
      expect(vow().matches(SankalpKind.paath, 'x'), isFalse);
    });
  });

  group('SankalpRepository', () {
    test('records progress only into matching active vows and reports completions', () async {
      final repo = SankalpRepositoryImpl(SankalpLocalDataSourceImpl(await memoryStore()));
      await repo.save(vow(target: 108));
      await repo.save(Sankalp(id: 'p', title: 'Paath', kind: SankalpKind.paath, target: 2, startDate: start, durationDays: 5));

      final first = await repo.recordProgress(kind: SankalpKind.jaap, refId: 'om', amount: 100, day: start);
      expect(first.getOrElse((_) => throw StateError('')), isEmpty);
      final second = await repo.recordProgress(kind: SankalpKind.jaap, refId: 'om', amount: 8, day: start);
      expect(second.getOrElse((_) => throw StateError('')).single.id, 'v');

      final all = (await repo.getAll()).getOrElse((_) => const []);
      expect(all.firstWhere((s) => s.id == 'p').progress, 0);
      expect(all.firstWhere((s) => s.id == 'v').progress, 108);
    });

    test('persists across instances', () async {
      final store = await memoryStore();
      await SankalpRepositoryImpl(SankalpLocalDataSourceImpl(store)).save(vow());
      final again = await SankalpRepositoryImpl(SankalpLocalDataSourceImpl(store)).getAll();
      expect(again.getOrElse((_) => const []).single.title, 'Vow');
    });
  });

  group('SankalpCubit', () {
    Future<SankalpCubit> build(Entitlements e) async {
      final repo = SankalpRepositoryImpl(SankalpLocalDataSourceImpl(await memoryStore()));
      return SankalpCubit(
        getSankalps: GetSankalps(repo),
        watchSankalps: WatchSankalps(repo),
        saveSankalp: SaveSankalp(repo),
        deleteSankalp: DeleteSankalp(repo),
        entitlements: e,
      );
    }

    test('free plan allows three active vows, Bhakti Plus is unlimited', () async {
      await withClock(Clock.fixed(DateTime(2027, 1, 1, 9)), () async {
        final e = Entitlements();
        final cubit = await build(e);
        await cubit.load();
        for (var i = 0; i < 3; i++) {
          expect(await cubit.start(title: 'V$i', kind: SankalpKind.jaap, target: 108, days: 7), SankalpStartResult.started);
          await Future<void>.delayed(Duration.zero);
        }
        expect(cubit.state.active, hasLength(3));
        expect(await cubit.start(title: 'V4', kind: SankalpKind.jaap, target: 108, days: 7), SankalpStartResult.needsPremium);
        e.premium.value = true;
        expect(await cubit.start(title: 'V4', kind: SankalpKind.jaap, target: 108, days: 7), SankalpStartResult.started);
        await cubit.close();
      });
    });

    test('rejects invalid input', () async {
      final cubit = await build(Entitlements());
      expect(await cubit.start(title: '  ', kind: SankalpKind.custom, target: 1, days: 1), SankalpStartResult.invalid);
      expect(await cubit.start(title: 'x', kind: SankalpKind.custom, target: 0, days: 1), SankalpStartResult.invalid);
      expect(await cubit.start(title: 'x', kind: SankalpKind.custom, target: 1, days: 0), SankalpStartResult.invalid);
      await cubit.close();
    });

    test('every template is a valid vow', () {
      for (final t in SankalpTemplate.all) {
        expect(t.target, greaterThan(0), reason: t.title);
        expect(t.days, inInclusiveRange(1, 1100), reason: t.title);
      }
    });
  });
}
