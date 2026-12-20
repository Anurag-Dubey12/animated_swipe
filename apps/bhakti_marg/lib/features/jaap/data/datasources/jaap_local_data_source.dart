import '../../../../core/storage/key_value_store.dart';
import '../../../../core/storage/seed_asset_loader.dart';
import '../models/jaap_models.dart';

abstract interface class JaapLocalDataSource {
  Future<List<JaapMantraModel>> getMantras();
  List<JaapSessionModel> getSessions();
  Future<void> putSessions(List<JaapSessionModel> sessions);
}

class JaapLocalDataSourceImpl implements JaapLocalDataSource {
  JaapLocalDataSourceImpl(this._store, this._seed);
  final KeyValueStore _store;
  final SeedAssetLoader _seed;
  static const _key = 'jaap.sessions.v1';

  @override
  Future<List<JaapMantraModel>> getMantras() async =>
      (await _seed.loadList('jaap_mantras')).map(JaapMantraModel.fromJson).toList();

  @override
  List<JaapSessionModel> getSessions() =>
      (_store.getJsonList(_key) ?? const []).map(JaapSessionModel.fromJson).toList();

  @override
  Future<void> putSessions(List<JaapSessionModel> sessions) =>
      _store.setJsonList(_key, sessions.map((s) => s.toJson()).toList());
}
