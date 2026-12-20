import '../../../../core/utils/typedefs.dart';
import '../entities/deity.dart';

abstract interface class DeityRepository {
  ResultFuture<List<Deity>> getDeities();
  ResultFuture<Deity> getDeity(String id);
}
