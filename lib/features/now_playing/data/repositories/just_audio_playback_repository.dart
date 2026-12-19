import 'package:just_audio/just_audio.dart';
import 'package:playz/features/library/domain/entities/local_track.dart';
import 'package:playz/features/now_playing/domain/repositories/playback_repository.dart';

class JustAudioPlaybackRepository implements PlaybackRepository {
  const JustAudioPlaybackRepository(this._player);
  final AudioPlayer _player;

  @override
  Future<void> play(List<LocalTrack> queue, int startIndex) async {
    final sources = queue
        .map((track) => AudioSource.uri(Uri.parse(track.filePath)))
        .toList();
    await _player.setAudioSources(sources, initialIndex: startIndex);
    await _player.play();
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> resume() => _player.play();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> skipNext() async {
    final count = _player.sequence.length;
    final index = _player.currentIndex;
    if (count == 0 || index == null) return;
    await _player.seek(Duration.zero, index: (index + 1) % count);
    await _player.play();
  }

  @override
  Future<void> skipPrevious() async {
    final count = _player.sequence.length;
    final index = _player.currentIndex;
    if (count == 0 || index == null) return;
    await _player.seek(Duration.zero, index: (index - 1 + count) % count);
    await _player.play();
  }

  @override
  Future<void> skipTo(int index) async {
    if (index < 0 || index >= _player.sequence.length) return;
    await _player.seek(Duration.zero, index: index);
    await _player.play();
  }
}
