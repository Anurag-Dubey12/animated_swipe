import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_x.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/festival.dart';
import '../repositories/festival_repository.dart';

class GetUpcomingFestivals implements UseCase<List<Festival>, DateTime> {
  const GetUpcomingFestivals(this._repository);
  final FestivalRepository _repository;

  @override
  ResultFuture<List<Festival>> call(DateTime from) async {
    final today = from.dateOnly;
    final result = await _repository.getFestivals();
    return result.map((list) => list.where((f) => !f.date.isBefore(today)).toList()
      ..sort((a, b) => a.date.compareTo(b.date)));
  }
}
