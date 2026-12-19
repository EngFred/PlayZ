import 'package:playz/features/library/domain/entities/local_track.dart';

class PlaybackQueue {
  const PlaybackQueue({this.tracks = const [], this.index = 0});
  final List<LocalTrack> tracks;
  final int index;

  LocalTrack? get currentTrack =>
      tracks.isEmpty || index >= tracks.length ? null : tracks[index];

  PlaybackQueue copyWith({List<LocalTrack>? tracks, int? index}) =>
      PlaybackQueue(tracks: tracks ?? this.tracks, index: index ?? this.index);
}
