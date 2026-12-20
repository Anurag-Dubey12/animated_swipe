import '../../../../core/utils/typedefs.dart';
import '../entities/likhit_naam.dart';

abstract interface class LikhitRepository {
  ResultFuture<LikhitStats> getStats();
  ResultFuture<LikhitStats> write({required String naamId, required DateTime day, int amount = 1});
}
