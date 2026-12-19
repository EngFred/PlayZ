import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playz/core/theme/app_theme.dart';
import 'package:playz/features/library/presentation/components/local_tracks_section.dart';
import 'package:playz/features/library/presentation/providers/local_library_provider.dart';
import 'package:playz/features/search/presentation/components/search_field.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});
  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final tracks =
        ref.watch(localLibraryProvider).asData?.value.tracks ?? const [];
    final query = _query.trim().toLowerCase();
    final results = tracks
        .where(
          (track) => '${track.title} ${track.artist} ${track.album}'
              .toLowerCase()
              .contains(query),
        )
        .toList();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Search',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Find a song in your collection.',
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 22),
            SearchField(onChanged: (value) => setState(() => _query = value)),
            const SizedBox(height: 22),
            if (query.isEmpty)
              const Expanded(
                child: Center(
                  child: Text(
                    'Search songs, artists, or albums',
                    style: TextStyle(color: AppColors.muted),
                  ),
                ),
              )
            else if (results.isEmpty)
              Expanded(
                child: Center(
                  child: Text(
                    'No matches for “${_query.trim()}”',
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ),
              )
            else
              Expanded(
                child: ListView(
                  children: [LocalTracksSection(tracks: results)],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
