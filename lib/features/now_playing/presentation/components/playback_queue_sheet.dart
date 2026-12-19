import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playz/core/theme/app_theme.dart';
import 'package:playz/features/now_playing/presentation/providers/playback_provider.dart';

Future<void> showPlaybackQueue(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _PlaybackQueueSheet(),
    );

class _PlaybackQueueSheet extends ConsumerWidget {
  const _PlaybackQueueSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(playbackQueueProvider);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Material(
      color: AppColors.canvas,
      clipBehavior: Clip.antiAlias,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .68,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 34,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.muted.withValues(alpha: .35),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 12, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Up next',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -.4,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${queue.tracks.length} songs in this queue',
                            style: const TextStyle(color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close queue',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.fromLTRB(12, 8, 12, 12 + bottom),
                  itemCount: queue.tracks.length,
                  itemBuilder: (context, index) {
                    final track = queue.tracks[index];
                    final isCurrent = index == queue.index;
                    return ListTile(
                      selected: isCurrent,
                      selectedTileColor: AppColors.gold.withValues(alpha: .1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      leading: isCurrent
                          ? const Icon(
                              Icons.equalizer_rounded,
                              color: AppColors.gold,
                            )
                          : Text(
                              '${index + 1}'.padLeft(2, '0'),
                              style: const TextStyle(color: AppColors.muted),
                            ),
                      title: Text(
                        track.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: isCurrent
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isCurrent ? AppColors.gold : AppColors.ink,
                        ),
                      ),
                      subtitle: Text(
                        track.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () async {
                        await ref
                            .read(playbackQueueProvider.notifier)
                            .playQueueIndex(index);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
