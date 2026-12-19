import 'package:playz/features/library/domain/entities/local_track.dart';
import 'package:playz/features/now_playing/domain/repositories/playback_repository.dart';

class PlayTrack {
  const PlayTrack(this._repository);
  final PlaybackRepository _repository;

  Future<void> call(List<LocalTrack> queue, int startIndex) =>
      _repository.play(queue, startIndex);
}
