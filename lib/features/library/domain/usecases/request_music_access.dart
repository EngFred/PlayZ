import 'package:playz/features/library/domain/entities/library_snapshot.dart';
import 'package:playz/features/library/domain/repositories/music_library_repository.dart';

class RequestMusicAccess {
  const RequestMusicAccess(this._repository);
  final MusicLibraryRepository _repository;

  Future<LibrarySnapshot> call() => _repository.requestAccessAndLoad();
}
