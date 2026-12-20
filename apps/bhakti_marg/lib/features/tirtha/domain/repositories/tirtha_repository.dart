import '../../../../core/utils/typedefs.dart';
import '../entities/tirtha.dart';

abstract interface class TirthaRepository {
  ResultFuture<List<Tirtha>> getTirthas();
  ResultFuture<TirthaMarks> getMarks();
  ResultFuture<TirthaMarks> toggleVisited(String id);
  ResultFuture<TirthaMarks> toggleWishlist(String id);
}
