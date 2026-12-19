import 'package:playz/features/library/domain/entities/local_track.dart';

class LibrarySnapshot {
  const LibrarySnapshot({
    required this.permissionGranted,
    required this.tracks,
  });
  final bool permissionGranted;
  final List<LocalTrack> tracks;
}
