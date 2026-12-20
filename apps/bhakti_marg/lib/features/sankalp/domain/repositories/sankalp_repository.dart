import '../../../../core/utils/typedefs.dart';
import '../entities/sankalp.dart';

abstract interface class SankalpRepository {
  /// Emits the full list after every change.
  Stream<List<Sankalp>> watch();
  ResultFuture<List<Sankalp>> getAll();
  ResultFuture<void> save(Sankalp sankalp);
  ResultFuture<void> delete(String id);

  /// Credits [amount] to every active sankalp matching [kind]/[refId] and
  /// returns those that became complete through this call.
  ResultFuture<List<Sankalp>> recordProgress({required SankalpKind kind, required String refId, required int amount, required DateTime day});
}
