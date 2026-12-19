import 'package:flutter/material.dart';
import 'package:playz/features/library/domain/entities/local_track.dart';

class LocalTracksSection extends StatelessWidget {
  const LocalTracksSection({super.key, required this.tracks});
  final List<LocalTrack> tracks;

  @override
  Widget build(BuildContext context) {
    if (tracks.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Songs  ·  ${tracks.length}',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        for (final track in tracks)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFFECE5D9),
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(Icons.music_note, color: Color(0xFFC79A45)),
            ),
            title: Text(
              track.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              '${track.artist}  ·  ${track.album}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.more_horiz),
          ),
      ],
    );
  }
}
