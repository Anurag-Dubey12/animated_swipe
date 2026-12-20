import '../../../../core/storage/key_value_store.dart';
import '../../../../core/storage/seed_asset_loader.dart';
import '../models/prayer_model.dart';

abstract interface class PrayerLocalDataSource {
  Future<List<PrayerModel>> getCached();
  Future<void> cache(List<PrayerModel> prayers);
  Future<List<PrayerModel>> getSeed();

  /// How many times [prayerId] was recited on [day] (yyyy-MM-dd).
  int paathCount(String prayerId, String day);
  Future<int> addPaath(String prayerId, String day);
}

class PrayerLocalDataSourceImpl implements PrayerLocalDataSource {
  PrayerLocalDataSourceImpl(this._store, this._seed);
  final KeyValueStore _store;
  final SeedAssetLoader _seed;
  static const _key = 'cache.prayers';

  @override
  Future<List<PrayerModel>> getCached() async => (_store.getJsonList(_key) ?? const []).map(PrayerModel.fromJson).toList();

  @override
  Future<void> cache(List<PrayerModel> prayers) => _store.setJsonList(_key, prayers.map((p) => p.toJson()).toList());

  @override
  Future<List<PrayerModel>> getSeed() async => (await _seed.loadList('prayers')).map(PrayerModel.fromJson).toList();

  String _paathKey(String id, String day) => 'paath.$day.$id';

  @override
  int paathCount(String prayerId, String day) => _store.getInt(_paathKey(prayerId, day)) ?? 0;

  @override
  Future<int> addPaath(String prayerId, String day) async {
    final next = paathCount(prayerId, day) + 1;
    await _store.setInt(_paathKey(prayerId, day), next);
    return next;
  }
}
