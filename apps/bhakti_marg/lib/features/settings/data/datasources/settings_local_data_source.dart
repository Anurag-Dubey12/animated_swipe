import '../../../../core/storage/key_value_store.dart';
import '../../domain/entities/app_settings.dart';
import '../models/app_settings_model.dart';

abstract interface class SettingsLocalDataSource {
  AppSettings read();
  Future<void> write(AppSettings settings);
}

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  SettingsLocalDataSourceImpl(this._store);
  final KeyValueStore _store;
  static const _key = 'settings.v1';

  @override
  AppSettings read() {
    final json = _store.getJson(_key);
    return json == null ? const AppSettings() : AppSettingsModel.fromJson(json);
  }

  @override
  Future<void> write(AppSettings settings) => _store.setJson(_key, AppSettingsModel.toJson(settings));
}
