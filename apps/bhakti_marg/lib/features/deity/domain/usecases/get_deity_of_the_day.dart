import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/deity.dart';
import '../repositories/deity_repository.dart';

/// Picks today's deity from the traditional weekday dedication
/// (Monday Shiva, Tuesday Hanuman, ...), preferring the user's Ishta Devta
/// when today is also their day.
class GetDeityOfTheDay implements UseCase<Deity, ({DateTime date, String? ishtaId})> {
  const GetDeityOfTheDay(this._repository);
  final DeityRepository _repository;

  static const _weekdayDefaults = {
    DateTime.monday: 'shiva',
    DateTime.tuesday: 'hanuman',
    DateTime.wednesday: 'ganesha',
    DateTime.thursday: 'vishnu',
    DateTime.friday: 'lakshmi',
    DateTime.saturday: 'shani',
    DateTime.sunday: 'surya',
  };

  @override
  ResultFuture<Deity> call(({DateTime date, String? ishtaId}) params) async {
    final result = await _repository.getDeities();
    return result.map((deities) {
      final ishta = deities.where((d) => d.id == params.ishtaId).firstOrNull;
      if (ishta != null && ishta.isDayOf(params.date)) return ishta;
      final id = _weekdayDefaults[params.date.weekday];
      return deities.firstWhere((d) => d.id == id, orElse: () => deities.first);
    });
  }
}
