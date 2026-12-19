import 'package:playz/features/library/domain/entities/local_track.dart';

enum TrackSortOrder {
  titleAscending('Title A–Z'),
  titleDescending('Title Z–A'),
  newestFirst('Latest first'),
  oldestFirst('Oldest first');

  const TrackSortOrder(this.label);
  final String label;

  int compare(LocalTrack a, LocalTrack b) => switch (this) {
    titleAscending => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
    titleDescending => b.title.toLowerCase().compareTo(a.title.toLowerCase()),
    newestFirst => b.dateAdded.compareTo(a.dateAdded),
    oldestFirst => a.dateAdded.compareTo(b.dateAdded),
  };
}
