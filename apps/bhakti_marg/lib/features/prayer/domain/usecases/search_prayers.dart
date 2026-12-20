import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/prayer.dart';
import '../repositories/prayer_repository.dart';

class SearchPrayers implements UseCase<List<Prayer>, String> {
  const SearchPrayers(this._repository);
  final PrayerRepository _repository;

  @override
  ResultFuture<List<Prayer>> call(String query) => _repository.search(query);
}
