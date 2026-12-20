import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/daily_verse.dart';
import '../repositories/verse_repository.dart';

/// Deterministic verse-of-the-day: everyone sees the same verse on a date.
class GetDailyVerse implements UseCase<DailyVerse, DateTime> {
  const GetDailyVerse(this._repository);
  final VerseRepository _repository;

  @override
  ResultFuture<DailyVerse> call(DateTime date) async {
    final result = await _repository.getVerses();
    return result.map((verses) {
      final dayIndex = DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
      return verses[dayIndex % verses.length];
    });
  }
}
