import '../../../../core/utils/typedefs.dart';
import '../entities/festival.dart';

abstract interface class FestivalRepository {
  ResultFuture<List<Festival>> getFestivals();
}
