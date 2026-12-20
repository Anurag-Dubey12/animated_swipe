import '../../../../core/utils/typedefs.dart';
import '../entities/prayer.dart';

abstract interface class PrayerRepository {
  ResultFuture<List<Prayer>> getPrayers({PrayerType? type, String? deityId});
  ResultFuture<Prayer> getPrayer(String id);
  ResultFuture<List<Prayer>> search(String query);
}
