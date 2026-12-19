import 'package:playz/features/library/domain/entities/library_snapshot.dart';

abstract interface class MusicLibraryRepository {
  Future<LibrarySnapshot> loadDeviceMusic();
  Future<LibrarySnapshot> requestAccessAndLoad();
}
