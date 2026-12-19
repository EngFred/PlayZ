import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:playz/core/logging/app_logger.dart';
import 'package:playz/features/library/domain/entities/local_track.dart';
import 'package:playz/features/now_playing/data/repositories/just_audio_playback_repository.dart';
import 'package:playz/features/now_playing/domain/entities/playback_queue.dart';
import 'package:playz/features/now_playing/domain/repositories/playback_repository.dart';
import 'package:playz/features/now_playing/domain/usecases/play_track.dart';

final audioPlayerProvider = Provider<AudioPlayer>((ref) {
  final player = AudioPlayer();
  ref.onDispose(player.dispose);
  return player;
});

final playbackRepositoryProvider = Provider<PlaybackRepository>(
  (ref) => JustAudioPlaybackRepository(ref.watch(audioPlayerProvider)),
);

final playTrackProvider = Provider<PlayTrack>(
  (ref) => PlayTrack(ref.watch(playbackRepositoryProvider)),
);

final playbackQueueProvider =
    NotifierProvider<PlaybackQueueController, PlaybackQueue>(
      PlaybackQueueController.new,
    );

final playerStateProvider = StreamProvider<PlayerState>(
  (ref) => ref.watch(audioPlayerProvider).playerStateStream,
);

final playerPositionProvider = StreamProvider<Duration>(
  (ref) => ref.watch(audioPlayerProvider).positionStream,
);

final playerDurationProvider = StreamProvider<Duration?>(
  (ref) => ref.watch(audioPlayerProvider).durationStream,
);

class PlaybackQueueController extends Notifier<PlaybackQueue> {
  @override
  PlaybackQueue build() {
    final subscription = ref
        .read(audioPlayerProvider)
        .currentIndexStream
        .listen((index) {
          if (index != null && state.tracks.isNotEmpty) {
            state = state.copyWith(index: index);
          }
        });
    ref.onDispose(subscription.cancel);
    return const PlaybackQueue();
  }

  Future<void> playTrack(
    LocalTrack selectedTrack,
    List<LocalTrack> tracks,
  ) async {
    final startIndex = tracks.indexWhere(
      (track) => track.id == selectedTrack.id,
    );
    if (startIndex < 0) return;
    state = PlaybackQueue(tracks: tracks, index: startIndex);
    try {
      await ref.read(playTrackProvider).call(tracks, startIndex);
      appLogger.i('Started playback: ${selectedTrack.title}');
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not play track: ${selectedTrack.title}',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<void> togglePlayback() async {
    final player = ref.read(audioPlayerProvider);
    if (player.playing) {
      await ref.read(playbackRepositoryProvider).pause();
    } else {
      await ref.read(playbackRepositoryProvider).resume();
    }
  }

  Future<void> next() => ref.read(playbackRepositoryProvider).skipNext();
  Future<void> previous() =>
      ref.read(playbackRepositoryProvider).skipPrevious();
  Future<void> playQueueIndex(int index) async {
    if (index < 0 || index >= state.tracks.length) return;
    await ref.read(playbackRepositoryProvider).skipTo(index);
  }

  Future<void> seek(Duration position) =>
      ref.read(playbackRepositoryProvider).seek(position);
}
