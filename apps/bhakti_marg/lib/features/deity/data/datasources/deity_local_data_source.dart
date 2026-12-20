import '../../../../core/storage/key_value_store.dart';
import '../../../../core/storage/seed_asset_loader.dart';
import '../models/deity_model.dart';

abstract interface class DeityLocalDataSource {
  Future<List<DeityModel>> getCached();
  Future<void> cache(List<DeityModel> deities);
  Future<List<DeityModel>> getSeed();
}

class DeityLocalDataSourceImpl implements DeityLocalDataSource {
  DeityLocalDataSourceImpl(this._store, this._seed);
  final KeyValueStore _store;
  final SeedAssetLoader _seed;
  static const _key = 'cache.deities';

  @override
  Future<List<DeityModel>> getCached() async =>
      (_store.getJsonList(_key) ?? const []).map(DeityModel.fromJson).toList();

  @override
  Future<void> cache(List<DeityModel> deities) =>
      _store.setJsonList(_key, deities.map((d) => d.toJson()).toList());

  @override
  Future<List<DeityModel>> getSeed() async =>
      (await _seed.loadList('deities')).map(DeityModel.fromJson).toList();
}
