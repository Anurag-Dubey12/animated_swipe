import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../audio_player/presentation/widgets/mini_player.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final tabs = [
      (Icons.home_outlined, Icons.home_rounded, l.navHome),
      (Icons.temple_hindu_outlined, Icons.temple_hindu_rounded, l.navDeities),
      (Icons.blur_circular_outlined, Icons.blur_circular_rounded, l.navJaap),
      (Icons.library_music_outlined, Icons.library_music_rounded, l.navLibrary),
      (Icons.person_outline_rounded, Icons.person_rounded, l.navProfile),
    ];
    return Scaffold(
      body: shell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayer(),
          NavigationBar(
            selectedIndex: shell.currentIndex,
            animationDuration: const Duration(milliseconds: 500),
            labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
            onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
            destinations: [
              for (final (icon, selected, label) in tabs)
                NavigationDestination(icon: Icon(icon), selectedIcon: Icon(selected), label: label),
            ],
          ),
        ],
      ),
    );
  }
}
