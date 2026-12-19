import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playz/features/library/presentation/providers/local_library_provider.dart';

final albumArtworkProvider = FutureProvider.family<Uint8List?, String>(
  (ref, artworkId) =>
      ref.read(deviceMusicDataSourceProvider).loadArtwork(artworkId),
);
