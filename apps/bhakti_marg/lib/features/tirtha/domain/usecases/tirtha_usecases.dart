import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../entities/tirtha.dart';
import '../repositories/tirtha_repository.dart';

class GetTirthas implements UseCase<List<Tirtha>, NoParams> {
  const GetTirthas(this._repo);
  final TirthaRepository _repo;
  @override
  ResultFuture<List<Tirtha>> call(NoParams params) => _repo.getTirthas();
}

class GetTirthaMarks implements UseCase<TirthaMarks, NoParams> {
  const GetTirthaMarks(this._repo);
  final TirthaRepository _repo;
  @override
  ResultFuture<TirthaMarks> call(NoParams params) => _repo.getMarks();
}

class ToggleVisited implements UseCase<TirthaMarks, String> {
  const ToggleVisited(this._repo);
  final TirthaRepository _repo;
  @override
  ResultFuture<TirthaMarks> call(String id) => _repo.toggleVisited(id);
}

class ToggleWishlist implements UseCase<TirthaMarks, String> {
  const ToggleWishlist(this._repo);
  final TirthaRepository _repo;
  @override
  ResultFuture<TirthaMarks> call(String id) => _repo.toggleWishlist(id);
}
