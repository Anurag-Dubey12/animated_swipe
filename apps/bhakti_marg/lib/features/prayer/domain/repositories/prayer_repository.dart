import '../../../../core/utils/typedefs.dart';
import '../entities/prayer.dart';

abstract interface class PrayerRepository {
  ResultFuture<List<Prayer>> getPrayers({PrayerType? type, String? deityId});
  ResultFuture<Prayer> getPrayer(String id);
  ResultFuture<List<Prayer>> search(String query);

  /// Today's recitation count for a prayer.
  ResultFuture<int> paathCount(String prayerId, DateTime day);

  /// Records one complete recitation and returns the new count for [day].
  ResultFuture<int> recordPaath(String prayerId, DateTime day);
}
