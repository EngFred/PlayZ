import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playz/core/theme/app_theme.dart';
import 'package:playz/features/library/presentation/components/local_tracks_section.dart';
import 'package:playz/features/library/presentation/providers/local_library_provider.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(localLibraryProvider);
    final snapshot = library.asData?.value;
    final tracks = snapshot?.tracks ?? const [];
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Your library',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: library.isLoading
                          ? null
                          : () => ref
                                .read(localLibraryProvider.notifier)
                                .rescanLibrary(),
                      tooltip: 'Scan library again',
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  snapshot == null
                      ? 'Your songs will appear here.'
                      : '${tracks.length} ${tracks.length == 1 ? 'song' : 'songs'} on this device',
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
                ),
                const SizedBox(height: 26),
                if (library.isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(36),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (library.hasError)
                  const _LibraryMessage(
                    icon: Icons.error_outline,
                    title: 'Couldn’t load your library',
                    detail: 'Check music access, then try scanning again.',
                  )
                else if (tracks.isEmpty)
                  const _LibraryMessage(
                    icon: Icons.album_outlined,
                    title: 'No songs found yet',
                    detail:
                        'Songs in your device music library will show up here.',
                  )
                else
                  LocalTracksSection(tracks: tracks),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LibraryMessage extends StatelessWidget {
  const _LibraryMessage({
    required this.icon,
    required this.title,
    required this.detail,
  });
  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 18),
    child: Column(
      children: [
        Icon(icon, color: AppColors.gold, size: 34),
        const SizedBox(height: 14),
        Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 7),
        Text(
          detail,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.muted, height: 1.4),
        ),
      ],
    ),
  );
}
