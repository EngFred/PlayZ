import 'package:playz/features/library/data/datasources/device_music_data_source.dart';
import 'package:playz/features/library/domain/entities/library_snapshot.dart';
import 'package:playz/features/library/domain/repositories/music_library_repository.dart';

class MusicLibraryRepositoryImpl implements MusicLibraryRepository {
  const MusicLibraryRepositoryImpl(this._dataSource);
  final DeviceMusicDataSource _dataSource;

  @override
  Future<LibrarySnapshot> loadDeviceMusic() async {
    final result = await _dataSource.checkAccessAndLoad();
    return LibrarySnapshot(
      permissionGranted: result.permissionGranted,
      tracks: result.tracks,
    );
  }

  @override
  Future<LibrarySnapshot> requestAccessAndLoad() async {
    final result = await _dataSource.requestAccessAndLoad();
    return LibrarySnapshot(
      permissionGranted: result.permissionGranted,
      tracks: result.tracks,
    );
  }
}
