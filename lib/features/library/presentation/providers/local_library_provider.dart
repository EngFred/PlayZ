import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playz/core/logging/app_logger.dart';
import 'package:playz/features/library/data/datasources/device_music_data_source.dart';
import 'package:playz/features/library/data/repositories/music_library_repository_impl.dart';
import 'package:playz/features/library/domain/entities/library_snapshot.dart';
import 'package:playz/features/library/domain/repositories/music_library_repository.dart';
import 'package:playz/features/library/domain/usecases/load_device_music.dart';
import 'package:playz/features/library/domain/usecases/request_music_access.dart';

final deviceMusicDataSourceProvider = Provider<DeviceMusicDataSource>(
  (ref) => const DeviceMusicDataSource(),
);

final musicLibraryRepositoryProvider = Provider<MusicLibraryRepository>(
  (ref) => MusicLibraryRepositoryImpl(ref.watch(deviceMusicDataSourceProvider)),
);

final loadDeviceMusicProvider = Provider<LoadDeviceMusic>(
  (ref) => LoadDeviceMusic(ref.watch(musicLibraryRepositoryProvider)),
);

final requestMusicAccessProvider = Provider<RequestMusicAccess>(
  (ref) => RequestMusicAccess(ref.watch(musicLibraryRepositoryProvider)),
);

final localLibraryProvider =
    AsyncNotifierProvider<LocalLibraryController, LibrarySnapshot>(
      LocalLibraryController.new,
    );

class LocalLibraryController extends AsyncNotifier<LibrarySnapshot> {
  @override
  Future<LibrarySnapshot> build() async {
    try {
      return await ref.read(loadDeviceMusicProvider).call();
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not check the device music library at startup.',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<void> requestAccessAndLoad() async {
    state = const AsyncLoading();
    try {
      state = AsyncData(await ref.read(requestMusicAccessProvider).call());
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not request access to the device music library.',
        error: error,
        stackTrace: stackTrace,
      );
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<void> rescanLibrary() async {
    final previous = state.asData?.value;
    try {
      state = AsyncData(await ref.read(loadDeviceMusicProvider).call());
    } catch (error, stackTrace) {
      appLogger.e(
        'Could not rescan the device music library.',
        error: error,
        stackTrace: stackTrace,
      );
      if (previous != null) {
        state = AsyncData(previous);
      } else {
        state = AsyncError(error, stackTrace);
      }
      rethrow;
    }
  }
}
