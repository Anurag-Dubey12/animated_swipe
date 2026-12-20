import 'dart:async';

import '../../../../core/utils/guard.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/sankalp.dart';
import '../../domain/repositories/sankalp_repository.dart';
import '../datasources/sankalp_local_data_source.dart';

class SankalpRepositoryImpl implements SankalpRepository {
  SankalpRepositoryImpl(this._local);
  final SankalpLocalDataSource _local;
  final _changes = StreamController<List<Sankalp>>.broadcast();

  Future<void> _commit(List<Sankalp> items) async {
    await _local.write(items);
    _changes.add(List.unmodifiable(items));
  }

  @override
  Stream<List<Sankalp>> watch() => _changes.stream;

  @override
  ResultFuture<List<Sankalp>> getAll() => guard(() async => _local.read());

  @override
  ResultFuture<void> save(Sankalp sankalp) => guard(() async {
        final items = _local.read();
        final i = items.indexWhere((s) => s.id == sankalp.id);
        i < 0 ? items.add(sankalp) : items[i] = sankalp;
        await _commit(items);
      });

  @override
  ResultFuture<void> delete(String id) => guard(() async {
        await _commit(_local.read()..removeWhere((s) => s.id == id));
      });

  @override
  ResultFuture<List<Sankalp>> recordProgress({
    required SankalpKind kind,
    required String refId,
    required int amount,
    required DateTime day,
  }) =>
      guard(() async {
        if (amount == 0) return const <Sankalp>[];
        final items = _local.read();
        final completed = <Sankalp>[];
        var changed = false;
        for (var i = 0; i < items.length; i++) {
          final s = items[i];
          if (!s.isActive(day) || !s.matches(kind, refId)) continue;
          final next = s.addProgress(day, amount);
          items[i] = next;
          changed = true;
          if (next.isComplete) completed.add(next);
        }
        if (changed) await _commit(items);
        return completed;
      });
}
