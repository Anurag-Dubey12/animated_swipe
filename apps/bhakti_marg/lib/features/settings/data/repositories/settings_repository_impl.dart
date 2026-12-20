import 'package:fpdart/fpdart.dart';

import '../../../../core/utils/guard.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_data_source.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._local);
  final SettingsLocalDataSource _local;

  @override
  ResultFuture<AppSettings> load() => guard(() async => _local.read());

  @override
  ResultVoid save(AppSettings settings) => guard(() async {
        await _local.write(settings);
        return unit;
      });
}
