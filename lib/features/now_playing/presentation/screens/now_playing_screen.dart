import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playz/core/theme/app_theme.dart';
import 'package:playz/features/library/presentation/components/local_tracks_section.dart';
import 'package:playz/features/now_playing/presentation/providers/playback_provider.dart';
import 'package:playz/features/now_playing/presentation/components/playback_queue_sheet.dart';

class NowPlayingScreen extends ConsumerWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(playbackQueueProvider);
    final track = queue.currentTrack;
    if (track == null) {
      return const Scaffold(
        body: Center(child: Text('Choose a song from your library.')),
      );
    }
    final isPlaying =
        ref.watch(playerStateProvider).asData?.value.playing ?? false;
    final position =
        ref.watch(playerPositionProvider).asData?.value ?? Duration.zero;
    final duration =
        ref.watch(playerDurationProvider).asData?.value ?? Duration.zero;
    final maxMs = duration.inMilliseconds
        .toDouble()
        .clamp(1, double.infinity)
        .toDouble();
    final valueMs = position.inMilliseconds
        .toDouble()
        .clamp(0, maxMs)
        .toDouble();
    final playback = ref.read(playbackQueueProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.keyboard_arrow_down),
                  ),
                  const Spacer(),
                  const Text(
                    'NOW PLAYING',
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Open queue',
                    onPressed: () => showPlaybackQueue(context),
                    icon: const Icon(Icons.queue_music_rounded),
                  ),
                ],
              ),
              const Spacer(),
              Expanded(
                flex: 7,
                child: AspectRatio(
                  aspectRatio: 1,
                  child: TrackArtwork(
                    artworkId: track.artworkId,
                    size: MediaQuery.sizeOf(context).width - 44,
                  ),
                ),
              ),
              const Spacer(),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  track.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.6,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  track.artist,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted),
                ),
              ),
              const SizedBox(height: 18),
              Slider(
                value: valueMs,
                max: maxMs,
                onChanged: duration == Duration.zero
                    ? null
                    : (value) =>
                          playback.seek(Duration(milliseconds: value.round())),
                activeColor: AppColors.gold,
              ),
              Padding(
                padding: const EdgeInsets.only(top: 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _format(position),
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      _format(duration),
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    onPressed: queue.tracks.length > 1
                        ? playback.previous
                        : null,
                    icon: const Icon(Icons.skip_previous_rounded, size: 36),
                  ),
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.ink,
                    child: IconButton(
                      onPressed: playback.togglePlayback,
                      tooltip: isPlaying ? 'Pause' : 'Play',
                      icon: Icon(
                        isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: queue.tracks.length > 1 ? playback.next : null,
                    icon: const Icon(Icons.skip_next_rounded, size: 36),
                  ),
                ],
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  String _format(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
