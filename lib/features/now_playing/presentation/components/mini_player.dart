import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playz/core/theme/app_theme.dart';
import 'package:playz/features/library/presentation/components/local_tracks_section.dart';
import 'package:playz/features/now_playing/presentation/providers/playback_provider.dart';
import 'package:playz/features/now_playing/presentation/components/playback_queue_sheet.dart';

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(playbackQueueProvider).currentTrack;
    if (track == null) return const SizedBox.shrink();
    final isPlaying =
        ref.watch(playerStateProvider).asData?.value.playing ?? false;
    return Material(
      color: AppColors.ink,
      child: InkWell(
        onTap: () => context.push('/now-playing'),
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              const SizedBox(width: 12),
              TrackArtwork(artworkId: track.artworkId, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      track.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      track.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Open queue',
                onPressed: () => showPlaybackQueue(context),
                icon: const Icon(
                  Icons.queue_music_rounded,
                  color: Colors.white70,
                ),
              ),
              IconButton(
                onPressed: () =>
                    ref.read(playbackQueueProvider.notifier).togglePlayback(),
                tooltip: isPlaying ? 'Pause' : 'Play',
                icon: Icon(
                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 29,
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}
