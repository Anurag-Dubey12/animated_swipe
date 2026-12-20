import '../../../../core/utils/guard.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/tirtha.dart';
import '../../domain/repositories/tirtha_repository.dart';
import '../datasources/tirtha_data_sources.dart';

class TirthaRepositoryImpl implements TirthaRepository {
  TirthaRepositoryImpl(this._local);
  final TirthaLocalDataSource _local;

  @override
  ResultFuture<List<Tirtha>> getTirthas() => guard(_local.loadTirthas);

  @override
  ResultFuture<TirthaMarks> getMarks() => guard(() async => _local.readMarks());

  Set<String> _toggle(Set<String> s, String id) => s.contains(id) ? ({...s}..remove(id)) : {...s, id};

  @override
  ResultFuture<TirthaMarks> toggleVisited(String id) => guard(() async {
        final m = _local.readMarks();
        // Visiting fulfils the wish.
        final visited = _toggle(m.visited, id);
        final next = TirthaMarks(visited: visited, wishlist: visited.contains(id) ? ({...m.wishlist}..remove(id)) : m.wishlist);
        await _local.writeMarks(next);
        return next;
      });

  @override
  ResultFuture<TirthaMarks> toggleWishlist(String id) => guard(() async {
        final m = _local.readMarks();
        final next = TirthaMarks(visited: m.visited, wishlist: _toggle(m.wishlist, id));
        await _local.writeMarks(next);
        return next;
      });
}
