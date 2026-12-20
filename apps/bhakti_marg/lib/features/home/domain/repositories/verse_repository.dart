import '../../../../core/utils/typedefs.dart';
import '../entities/daily_verse.dart';

abstract interface class VerseRepository {
  ResultFuture<List<DailyVerse>> getVerses();
}
