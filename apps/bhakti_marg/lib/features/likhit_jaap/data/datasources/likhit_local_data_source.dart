import '../../../../core/storage/key_value_store.dart';
import '../../domain/entities/likhit_naam.dart';

abstract interface class LikhitLocalDataSource {
  LikhitStats read();
  Future<void> write(LikhitStats stats);
}

class LikhitLocalDataSourceImpl implements LikhitLocalDataSource {
  LikhitLocalDataSourceImpl(this._store);
  final KeyValueStore _store;
  static const _key = 'likhit.v1';

  static Map<String, int> _ints(Object? m) => (m as Map? ?? const {}).map((k, v) => MapEntry(k as String, (v as num).toInt()));

  @override
  LikhitStats read() {
    final j = _store.getJson(_key);
    if (j == null) return const LikhitStats();
    return LikhitStats(totals: _ints(j['totals']), daily: _ints(j['daily']));
  }

  @override
  Future<void> write(LikhitStats s) => _store.setJson(_key, {'totals': s.totals, 'daily': s.daily});
}
