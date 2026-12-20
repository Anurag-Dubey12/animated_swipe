import '../../../../core/storage/key_value_store.dart';
import '../../../../core/storage/seed_asset_loader.dart';
import '../../domain/entities/tirtha.dart';

abstract interface class TirthaLocalDataSource {
  Future<List<Tirtha>> loadTirthas();
  TirthaMarks readMarks();
  Future<void> writeMarks(TirthaMarks marks);
}

class TirthaLocalDataSourceImpl implements TirthaLocalDataSource {
  TirthaLocalDataSourceImpl(this._seed, this._store);
  final SeedAssetLoader _seed;
  final KeyValueStore _store;
  static const _visited = 'tirtha.visited';
  static const _wish = 'tirtha.wishlist';

  @override
  Future<List<Tirtha>> loadTirthas() async => (await _seed.loadList('tirthas')).map(_fromJson).toList();

  static Tirtha _fromJson(Map<String, dynamic> j) => Tirtha(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        nameNative: j['nameNative'] as String? ?? '',
        place: j['place'] as String? ?? '',
        state: j['state'] as String? ?? '',
        description: j['description'] as String? ?? '',
        bestTime: j['bestTime'] as String? ?? '',
        lat: (j['lat'] as num?)?.toDouble() ?? 0,
        lng: (j['lng'] as num?)?.toDouble() ?? 0,
        categories: List<String>.from(j['categories'] as List? ?? const []),
        deityIds: List<String>.from(j['deityIds'] as List? ?? const []),
        tradition: j['tradition'] as String? ?? 'hindu',
      );

  @override
  TirthaMarks readMarks() => TirthaMarks(
        visited: _store.getStringList(_visited).toSet(),
        wishlist: _store.getStringList(_wish).toSet(),
      );

  @override
  Future<void> writeMarks(TirthaMarks m) async {
    await _store.setStringList(_visited, m.visited.toList());
    await _store.setStringList(_wish, m.wishlist.toList());
  }
}
