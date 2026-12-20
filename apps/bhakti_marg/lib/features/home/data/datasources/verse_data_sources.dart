import '../../../../core/constants/app_constants.dart';
import '../../../../core/data/remote_content_client.dart';
import '../../../../core/storage/key_value_store.dart';
import '../../../../core/storage/seed_asset_loader.dart';
import '../models/daily_verse_model.dart';

abstract interface class VerseRemoteDataSource {
  Future<List<DailyVerseModel>> fetchVerses();
}

class VerseRemoteDataSourceImpl implements VerseRemoteDataSource {
  VerseRemoteDataSourceImpl(this._client);
  final RemoteContentClient _client;

  @override
  Future<List<DailyVerseModel>> fetchVerses() async =>
      (await _client.fetchCollection(Collections.verses)).map(DailyVerseModel.fromJson).toList()
        ..sort((a, b) => a.id.compareTo(b.id));
}

abstract interface class VerseLocalDataSource {
  Future<List<DailyVerseModel>> getCached();
  Future<void> cache(List<DailyVerseModel> items);
  Future<List<DailyVerseModel>> getSeed();
}

class VerseLocalDataSourceImpl implements VerseLocalDataSource {
  VerseLocalDataSourceImpl(this._store, this._seed);
  final KeyValueStore _store;
  final SeedAssetLoader _seed;
  static const _key = 'cache.verses';

  @override
  Future<List<DailyVerseModel>> getCached() async =>
      (_store.getJsonList(_key) ?? const []).map(DailyVerseModel.fromJson).toList();

  @override
  Future<void> cache(List<DailyVerseModel> items) =>
      _store.setJsonList(_key, items.map((v) => v.toJson()).toList());

  @override
  Future<List<DailyVerseModel>> getSeed() async =>
      (await _seed.loadList('verses')).map(DailyVerseModel.fromJson).toList();
}
