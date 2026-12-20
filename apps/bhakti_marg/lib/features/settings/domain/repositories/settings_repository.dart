import '../../../../core/utils/typedefs.dart';
import '../entities/app_settings.dart';

abstract interface class SettingsRepository {
  ResultFuture<AppSettings> load();
  ResultVoid save(AppSettings settings);
}
