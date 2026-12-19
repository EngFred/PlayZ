import 'package:flutter_test/flutter_test.dart';
import 'package:playz/features/library/data/datasources/library_preferences_data_source.dart';
import 'package:playz/features/library/domain/entities/local_track.dart';
import 'package:playz/features/library/domain/entities/track_sort_order.dart';

class _MemoryPreferences implements LibraryPreferencesStore {
  final Map<String, String> values = {};

  @override
  Future<String?> getString(String key) async => values[key];

  @override
  Future<void> setString(String key, String value) async {
    values[key] = value;
  }
}

void main() {
  test('exposes only the four requested sort choices', () {
    expect(TrackSortOrder.values.map((order) => order.label), [
      'Title A–Z',
      'Title Z–A',
      'Latest first',
      'Oldest first',
    ]);
  });

  test('sorts titles both ways and dates from newest or oldest', () {
    const alpha = LocalTrack(
      id: 'a',
      title: 'Alpha',
      artist: '',
      album: '',
      filePath: '',
      dateAdded: 100,
    );
    const zulu = LocalTrack(
      id: 'z',
      title: 'Zulu',
      artist: '',
      album: '',
      filePath: '',
      dateAdded: 300,
    );
    const middle = LocalTrack(
      id: 'm',
      title: 'Middle',
      artist: '',
      album: '',
      filePath: '',
      dateAdded: 200,
    );
    final tracks = [zulu, middle, alpha];

    for (final order in TrackSortOrder.values) {
      final sorted = [...tracks]..sort(order.compare);
      expect(sorted.map((track) => track.id).toList(), switch (order) {
        TrackSortOrder.titleAscending => ['a', 'm', 'z'],
        TrackSortOrder.titleDescending => ['z', 'm', 'a'],
        TrackSortOrder.newestFirst => ['z', 'm', 'a'],
        TrackSortOrder.oldestFirst => ['a', 'm', 'z'],
      });
    }
  });

  test('persists and reloads the selected sort choice', () async {
    final store = _MemoryPreferences();
    final preferences = LibraryPreferencesDataSource(preferences: store);

    await preferences.saveSortOrder(TrackSortOrder.newestFirst);

    expect(await preferences.loadSortOrder(), TrackSortOrder.newestFirst);
  });
}
