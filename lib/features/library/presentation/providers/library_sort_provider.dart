import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playz/core/logging/app_logger.dart';
import 'package:playz/features/library/data/datasources/library_preferences_data_source.dart';
import 'package:playz/features/library/domain/entities/track_sort_order.dart';

final libraryPreferencesDataSourceProvider =
    Provider<LibraryPreferencesDataSource>(
      (ref) => LibraryPreferencesDataSource(),
    );

final librarySortOrderProvider =
    AsyncNotifierProvider<LibrarySortController, TrackSortOrder>(
      LibrarySortController.new,
    );

class LibrarySortController extends AsyncNotifier<TrackSortOrder> {
  @override
  Future<TrackSortOrder> build() =>
      ref.watch(libraryPreferencesDataSourceProvider).loadSortOrder();

  Future<void> setSortOrder(TrackSortOrder order) async {
    state = AsyncData(order);
    try {
      await ref.read(libraryPreferencesDataSourceProvider).saveSortOrder(order);
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not save the library sort order.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
