import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playz/app/playz_app.dart';
import 'package:playz/features/library/domain/entities/library_snapshot.dart';
import 'package:playz/features/library/domain/entities/local_track.dart';
import 'package:playz/features/library/domain/repositories/music_library_repository.dart';
import 'package:playz/features/library/presentation/providers/local_library_provider.dart';

class _FakeLibraryRepository implements MusicLibraryRepository {
  bool permissionGranted = false;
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
  Future<LibrarySnapshot> loadDeviceMusic() async => LibrarySnapshot(
    permissionGranted: permissionGranted,
    tracks: permissionGranted ? tracks : const [],
  );

  @override
  Future<LibrarySnapshot> requestAccessAndLoad() async {
    permissionGranted = true;
    return loadDeviceMusic();
  }
}

void main() {
  testWidgets('first run asks for access before showing the real library', (
    tester,
  ) async {
    final repository = _FakeLibraryRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          musicLibraryRepositoryProvider.overrideWithValue(repository),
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

    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'mira');
    await tester.pumpAndSettle();
    expect(find.text('Night Drive'), findsOneWidget);
  });
}
