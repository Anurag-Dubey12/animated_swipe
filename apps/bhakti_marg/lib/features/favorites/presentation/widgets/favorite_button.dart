import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/services/haptics_service.dart';
import '../../domain/entities/favorite.dart';
import '../cubit/favorites_cubit.dart';

/// Heart toggle with a springy pop.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.kind, required this.id, this.color});
  final FavoriteKind kind;
  final String id;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final fav = context.select((FavoritesCubit c) => c.state.contains(favoriteKey(kind, id)));
    return IconButton(
      tooltip: fav ? 'Remove from favourites' : 'Add to favourites',
      onPressed: () {
        sl<HapticsService>().light();
        context.read<FavoritesCubit>().toggle(kind, id);
      },
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, a) => ScaleTransition(scale: CurvedAnimation(parent: a, curve: Curves.elasticOut), child: child),
        child: Icon(
          fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          key: ValueKey(fav),
          color: fav ? const Color(0xFFE53958) : color,
        ),
      ),
    );
  }
}
