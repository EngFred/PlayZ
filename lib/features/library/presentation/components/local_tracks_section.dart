import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playz/core/theme/app_theme.dart';
import 'package:playz/features/library/domain/entities/local_track.dart';
import 'package:playz/features/library/presentation/providers/artwork_provider.dart';

class LocalTracksSection extends StatelessWidget {
  const LocalTracksSection({
    super.key,
    required this.tracks,
    required this.onTrackTap,
    this.currentTrackId,
  });
  final List<LocalTrack> tracks;
  final ValueChanged<LocalTrack> onTrackTap;
  final String? currentTrackId;

  @override
  Widget build(BuildContext context) {
    if (tracks.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final track in tracks)
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => onTrackTap(track),
              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    children: [
                      TrackArtwork(artworkId: track.artworkId),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              track.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: track.id == currentTrackId
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: track.id == currentTrackId
                                    ? AppColors.gold
                                    : AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${track.artist}  ·  ${track.album}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppColors.muted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        track.id == currentTrackId
                            ? Icons.graphic_eq
                            : Icons.play_circle_outline,
                        color: track.id == currentTrackId
                            ? AppColors.gold
                            : AppColors.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class TrackArtwork extends ConsumerWidget {
  const TrackArtwork({super.key, this.artworkId, this.size = 48});
  final String? artworkId;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes = artworkId == null
        ? null
        : ref.watch(albumArtworkProvider(artworkId!)).asData?.value;
    return ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: SizedBox.square(
        dimension: size,
        child: bytes == null
            ? const ColoredBox(
                color: Color(0xFFECE5D9),
                child: Icon(Icons.album_outlined, color: AppColors.gold),
              )
            : Image.memory(
                bytes,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const ColoredBox(
                  color: Color(0xFFECE5D9),
                  child: Icon(Icons.album_outlined, color: AppColors.gold),
                ),
              ),
      ),
    );
  }
}
