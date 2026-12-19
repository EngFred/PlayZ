class LocalTrack {
  const LocalTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.filePath,
  });

  factory LocalTrack.fromMap(Map<String, dynamic> map) => LocalTrack(
    id: map['id'] as String,
    title: map['title'] as String? ?? 'Unknown title',
    artist: map['artist'] as String? ?? 'Unknown artist',
    album: map['album'] as String? ?? 'Unknown album',
    filePath: map['uri'] as String,
  );

  final String id;
  final String title;
  final String artist;
  final String album;
  final String filePath;
}
