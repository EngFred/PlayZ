class LocalTrack {
  const LocalTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.filePath,
    this.artworkId,
    this.dateAdded = 0,
  });

  factory LocalTrack.fromMap(Map<String, dynamic> map) => LocalTrack(
    id: map['id'] as String,
    title: map['title'] as String? ?? 'Unknown title',
    artist: map['artist'] as String? ?? 'Unknown artist',
    album: map['album'] as String? ?? 'Unknown album',
    filePath: map['uri'] as String,
    artworkId: map['artworkId'] as String?,
    dateAdded: (map['dateAdded'] as num?)?.toInt() ?? 0,
  );

  final String id;
  final String title;
  final String artist;
  final String album;
  final String filePath;
  final String? artworkId;
  final int dateAdded;
}
