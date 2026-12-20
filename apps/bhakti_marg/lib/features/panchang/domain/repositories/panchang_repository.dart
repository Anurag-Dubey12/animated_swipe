import '../../../../core/utils/typedefs.dart';
import '../entities/panchang.dart';

abstract interface class PanchangRepository {
  ResultFuture<Panchang> getPanchang(DateTime date, PanchangLocation location);
  ResultFuture<List<VratDay>> getVratDays(DateTime from, DateTime to, PanchangLocation location);
}
