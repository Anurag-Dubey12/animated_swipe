import '../../../../core/utils/typedefs.dart';

abstract interface class FavoritesRepository {
  ResultFuture<Set<String>> getFavorites();
  ResultFuture<Set<String>> toggle(String key);
}
