import 'package:flutter/services.dart';
import 'package:playz/core/logging/app_logger.dart';
import 'package:playz/features/library/domain/entities/local_track.dart';

class DeviceMusicDataSource {
  const DeviceMusicDataSource({
    this._channel = const MethodChannel('playz/local_music'),
  });

  final MethodChannel _channel;

  Future<DeviceMusicResult> checkAccessAndLoad() async {
    appLogger.d('Checking existing music-library access.');
    final result = await _invoke('checkMusicAccess');
    if (result == null) {
      return const DeviceMusicResult(permissionGranted: false, tracks: []);
    }
    final mapped = _mapResult(result);
    appLogger.i(
      'Music access check complete: granted=${mapped.permissionGranted}, tracks=${mapped.tracks.length}.',
    );
    return mapped;
  }

  DeviceMusicResult _mapResult(Map<String, dynamic> result) {
    final tracks = (result['tracks'] as List<dynamic>? ?? const [])
        .map(
          (item) => LocalTrack.fromMap(Map<String, dynamic>.from(item as Map)),
        )
        .toList(growable: false);
    return DeviceMusicResult(
      permissionGranted: result['permissionGranted'] == true,
      tracks: tracks,
    );
  }

  Future<DeviceMusicResult> requestAccessAndLoad() async {
    appLogger.d('Requesting music-library access and loading tracks.');
    final result = await _invoke('requestMusicAccess');
    if (result == null) {
      return const DeviceMusicResult(permissionGranted: false, tracks: []);
    }
    final mapped = _mapResult(result);
    appLogger.i(
      'Music-library request complete: granted=${mapped.permissionGranted}, tracks=${mapped.tracks.length}.',
    );
    return mapped;
  }

  Future<Uint8List?> loadArtwork(String artworkId) async {
    try {
      return await _channel.invokeMethod<Uint8List>('loadArtwork', {
        'id': artworkId,
      });
    } catch (error, stackTrace) {
      appLogger.w(
        'Could not load album artwork.',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<Map<String, dynamic>?> _invoke(String method) async {
    try {
      return await _channel.invokeMapMethod<String, dynamic>(method);
    } catch (error, stackTrace) {
      appLogger.e(
        'Native music-library call failed: $method',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}

class DeviceMusicResult {
  const DeviceMusicResult({
    required this.permissionGranted,
    required this.tracks,
  });
  final bool permissionGranted;
  final List<LocalTrack> tracks;
}
