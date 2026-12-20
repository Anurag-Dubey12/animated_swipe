import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/divine_background.dart';
import '../../../deity/domain/entities/deity.dart';
import '../../../deity/domain/usecases/get_deities.dart';
import '../../../deity/presentation/widgets/deity_card.dart';
import '../../../prayer/domain/entities/prayer.dart';
import '../../../prayer/domain/usecases/get_prayers.dart';
import '../../../prayer/presentation/widgets/prayer_tile.dart';
import '../../domain/entities/favorite.dart';
import '../cubit/favorites_cubit.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  late final Future<(List<Deity>, List<Prayer>)> _data = () async {
    final (d, p) = await (sl<GetDeities>()(const NoParams()), sl<GetPrayers>()(const PrayerFilter())).wait;
    return (d.getOrElse((_) => const <Deity>[]), p.getOrElse((_) => const <Prayer>[]));
  }();

  @override
  Widget build(BuildContext context) {
    final favs = context.watch<FavoritesCubit>().state;
    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
      body: DivineBackground(
        showMandala: false,
        child: FutureBuilder(
          future: _data,
          builder: (context, snap) {
            if (!snap.hasData) return const LoadingView();
            final (deities, prayers) = snap.data!;
            final d = deities.where((x) => favs.contains(favoriteKey(FavoriteKind.deity, x.id))).toList();
            final p = prayers.where((x) => favs.contains(favoriteKey(FavoriteKind.prayer, x.id))).toList();
            if (d.isEmpty && p.isEmpty) {
              return const MessageView(title: 'No favourites yet', message: 'Tap the ♡ on any deity, aarti or mantra to keep it here.', icon: Icons.favorite_border_rounded);
            }
            return CustomScrollView(
              slivers: [
                if (d.isNotEmpty) ...[
                  const SliverToBoxAdapter(child: SectionHeader(title: 'Deities')),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverGrid.builder(
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 200, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.82),
                      itemCount: d.length,
                      itemBuilder: (_, i) => DeityCard(deity: d[i]),
                    ),
                  ),
                ],
                if (p.isNotEmpty) ...[
                  const SliverToBoxAdapter(child: SectionHeader(title: 'Aarti, mantra & more')),
                  SliverList.separated(
                    itemCount: p.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: PrayerTile(prayer: p[i])),
                  ),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            );
          },
        ),
      ),
    );
  }
}
