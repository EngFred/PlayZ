import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:playz/core/theme/app_theme.dart';

class PlayZShell extends StatelessWidget {
  const PlayZShell({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isSearch = GoRouterState.of(context).uri.path == '/search';
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: isSearch ? 1 : 0,
        onDestinationSelected: (index) =>
            context.go(index == 1 ? '/search' : '/'),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.library_music_outlined),
            selectedIcon: Icon(Icons.library_music),
            label: 'Library',
          ),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
        ],
      ),
    );
  }
}
