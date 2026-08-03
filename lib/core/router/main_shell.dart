import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/radio/presentation/widgets/mini_player.dart';
import '../../widgets/offline_banner.dart';
import '../theme/app_colors.dart';

class MainShell extends StatelessWidget {
  const MainShell({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(child: navigationShell),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayer(),
          BottomNavigationBar(
            currentIndex: navigationShell.currentIndex,
            onTap: (index) => navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            ),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.grid_view_rounded),
                activeIcon: Icon(Icons.grid_view_rounded),
                label: '首頁',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.play_circle_outline),
                activeIcon: Icon(Icons.play_circle),
                label: '影音',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.radio_outlined),
                activeIcon: Icon(Icons.radio),
                label: '講客',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.landscape_outlined),
                activeIcon: Icon(Icons.landscape),
                label: '客庄',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.how_to_vote_outlined),
                activeIcon: Icon(Icons.how_to_vote),
                label: '投票',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.menu),
                activeIcon: Icon(Icons.menu),
                label: 'More',
              ),
            ],
            selectedItemColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}
