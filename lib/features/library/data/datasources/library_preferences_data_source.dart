import 'package:playz/features/library/domain/entities/track_sort_order.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LibraryPreferencesDataSource {
  LibraryPreferencesDataSource({LibraryPreferencesStore? preferences})
    : _preferences = preferences ?? _SharedPreferencesLibraryStore();

  final LibraryPreferencesStore _preferences;
  static const _sortOrderKey = 'library_sort_order';

  Future<TrackSortOrder> loadSortOrder() async {
    final stored = await _preferences.getString(_sortOrderKey);
    return TrackSortOrder.values.firstWhere(
      (order) => order.name == stored,
      orElse: () => TrackSortOrder.titleAscending,
    );
  }

  Future<void> saveSortOrder(TrackSortOrder order) =>
      _preferences.setString(_sortOrderKey, order.name);
}

abstract interface class LibraryPreferencesStore {
  Future<String?> getString(String key);
  Future<void> setString(String key, String value);
}

class _SharedPreferencesLibraryStore implements LibraryPreferencesStore {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  @override
  Future<String?> getString(String key) => _preferences.getString(key);

  @override
  Future<void> setString(String key, String value) =>
      _preferences.setString(key, value);
}
