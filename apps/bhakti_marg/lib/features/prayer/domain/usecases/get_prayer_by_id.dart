import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/prayer.dart';
import '../repositories/prayer_repository.dart';

class GetPrayerById implements UseCase<Prayer, String> {
  const GetPrayerById(this._repository);
  final PrayerRepository _repository;

  @override
  ResultFuture<Prayer> call(String id) => _repository.getPrayer(id);
}
