import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedefs.dart';
import '../repositories/favorites_repository.dart';

class GetFavorites implements UseCase<Set<String>, NoParams> {
  const GetFavorites(this._repository);
  final FavoritesRepository _repository;
  @override
  ResultFuture<Set<String>> call(NoParams params) => _repository.getFavorites();
}

class ToggleFavorite implements UseCase<Set<String>, String> {
  const ToggleFavorite(this._repository);
  final FavoritesRepository _repository;
  @override
  ResultFuture<Set<String>> call(String key) => _repository.toggle(key);
}
