import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playz/app/playz_app.dart';
import 'package:playz/features/library/domain/entities/library_snapshot.dart';
import 'package:playz/features/library/domain/entities/local_track.dart';
import 'package:playz/features/library/domain/repositories/music_library_repository.dart';
import 'package:playz/features/library/presentation/providers/local_library_provider.dart';
import 'package:playz/features/now_playing/domain/repositories/playback_repository.dart';
import 'package:playz/features/now_playing/presentation/providers/playback_provider.dart';

class _FakeLibraryRepository implements MusicLibraryRepository {
  bool permissionGranted = false;
  int scanCount = 0;
  static const tracks = [
    LocalTrack(
      id: 'track-1',
      title: 'Night Drive',
      artist: 'Mira Lane',
      album: 'Low Lights',
      filePath: 'content://audio/track-1',
    ),
  ];

  @override
  Future<LibrarySnapshot> loadDeviceMusic() async {
    scanCount++;
    return LibrarySnapshot(
      permissionGranted: permissionGranted,
      tracks: permissionGranted ? tracks : const [],
    );
  }

  @override
  Future<LibrarySnapshot> requestAccessAndLoad() async {
    permissionGranted = true;
    return loadDeviceMusic();
  }
}

class _FakePlaybackRepository implements PlaybackRepository {
  String? lastPlayedTrackId;
  @override
  Future<void> play(List<LocalTrack> queue, int startIndex) async {
    lastPlayedTrackId = queue[startIndex].id;
  }

  @override
  Future<void> pause() async {}
  @override
  Future<void> resume() async {}
  @override
  Future<void> seek(Duration position) async {}
  @override
  Future<void> skipNext() async {}
  @override
  Future<void> skipPrevious() async {}
  @override
  Future<void> skipTo(int index) async {}
}

void main() {
  testWidgets('first run asks for access before showing the real library', (
    tester,
  ) async {
    final repository = _FakeLibraryRepository();
    final playbackRepository = _FakePlaybackRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          musicLibraryRepositoryProvider.overrideWithValue(repository),
          playbackRepositoryProvider.overrideWithValue(playbackRepository),
        ],
        child: const PlayZApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Every song,\nright where it belongs.'), findsOneWidget);
    expect(find.text('Play'), findsOneWidget);
    expect(find.text('Z'), findsOneWidget);
    expect(find.text('Find my music'), findsOneWidget);
    expect(find.text('Your library'), findsNothing);

    await tester.tap(find.text('Find my music'));
    await tester.pumpAndSettle();

    expect(find.text('Your library'), findsOneWidget);
    expect(find.text('Night Drive'), findsOneWidget);
    expect(find.text('Find my music'), findsNothing);

    await tester.tap(find.byTooltip('Search library'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'mira');
    await tester.pumpAndSettle();
    expect(find.text('Night Drive'), findsOneWidget);

    await tester.tap(find.text('Night Drive'));
    await tester.pumpAndSettle();
    expect(playbackRepository.lastPlayedTrackId, 'track-1');
    expect(find.text('Night Drive'), findsNWidgets(2));

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Device music access'), findsOneWidget);

    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 350));
    await tester.pumpAndSettle();
    expect(repository.scanCount, greaterThanOrEqualTo(3));
  });
}
