import '../../../../core/storage/key_value_store.dart';
import '../../../../core/storage/seed_asset_loader.dart';
import '../models/festival_model.dart';

abstract interface class FestivalLocalDataSource {
  Future<List<FestivalModel>> getCached();
  Future<void> cache(List<FestivalModel> items);
  Future<List<FestivalModel>> getSeed();
}

class FestivalLocalDataSourceImpl implements FestivalLocalDataSource {
  FestivalLocalDataSourceImpl(this._store, this._seed);
  final KeyValueStore _store;
  final SeedAssetLoader _seed;
  static const _key = 'cache.festivals';

  @override
  Future<List<FestivalModel>> getCached() async =>
      (_store.getJsonList(_key) ?? const []).map(FestivalModel.fromJson).toList();

  @override
  Future<void> cache(List<FestivalModel> items) =>
      _store.setJsonList(_key, items.map((f) => f.toJson()).toList());

  @override
  Future<List<FestivalModel>> getSeed() async =>
      (await _seed.loadList('festivals')).map(FestivalModel.fromJson).toList();
}
