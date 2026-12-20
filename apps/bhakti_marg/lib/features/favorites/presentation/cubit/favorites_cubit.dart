import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/favorite.dart';
import '../../domain/usecases/favorites_usecases.dart';

class FavoritesCubit extends Cubit<Set<String>> {
  FavoritesCubit({required GetFavorites getFavorites, required ToggleFavorite toggleFavorite})
      : _get = getFavorites,
        _toggle = toggleFavorite,
        super(const {});

  final GetFavorites _get;
  final ToggleFavorite _toggle;

  Future<void> load() async => (await _get(const NoParams())).match((_) {}, emit);

  bool isFavorite(FavoriteKind kind, String id) => state.contains(favoriteKey(kind, id));

  Future<void> toggle(FavoriteKind kind, String id) async {
    final key = favoriteKey(kind, id);
    // Optimistic update for a snappy heart animation.
    emit(state.contains(key) ? ({...state}..remove(key)) : {...state, key});
    (await _toggle(key)).match((_) {}, emit);
  }
}
