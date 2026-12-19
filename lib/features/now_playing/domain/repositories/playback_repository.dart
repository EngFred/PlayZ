import 'package:playz/features/library/domain/entities/local_track.dart';

abstract interface class PlaybackRepository {
  Future<void> play(List<LocalTrack> queue, int startIndex);
  Future<void> pause();
  Future<void> resume();
  Future<void> seek(Duration position);
  Future<void> skipNext();
  Future<void> skipPrevious();
  Future<void> skipTo(int index);
}
