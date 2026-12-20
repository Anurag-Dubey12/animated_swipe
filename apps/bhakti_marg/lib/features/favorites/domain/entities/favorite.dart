enum FavoriteKind { deity, prayer, mantra }

/// Favourites are stored as `kind:id` keys, e.g. `prayer:hanuman-chalisa`.
String favoriteKey(FavoriteKind kind, String id) => '${kind.name}:$id';
