import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playz/core/theme/app_theme.dart';
import 'package:playz/features/now_playing/presentation/components/mini_player.dart';
import 'package:playz/features/now_playing/presentation/providers/playback_provider.dart';

class PlayZShell extends ConsumerWidget {
  const PlayZShell({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSettings = GoRouterState.of(context).uri.path == '/settings';
    final isNowPlaying = GoRouterState.of(context).uri.path == '/now-playing';
    final hasCurrentTrack =
        ref.watch(playbackQueueProvider).currentTrack != null;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: child,
      bottomNavigationBar: isNowPlaying
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hasCurrentTrack) const MiniPlayer(),
                NavigationBar(
                  selectedIndex: isSettings ? 1 : 0,
                  onDestinationSelected: (index) =>
                      context.go(index == 1 ? '/settings' : '/'),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.library_music_outlined),
                      selectedIcon: Icon(Icons.library_music),
                      label: 'Library',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.settings_outlined),
                      selectedIcon: Icon(Icons.settings),
                      label: 'Settings',
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}
