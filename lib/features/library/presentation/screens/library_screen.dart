import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playz/core/theme/app_theme.dart';
import 'package:playz/features/library/domain/entities/local_track.dart';
import 'package:playz/features/library/presentation/components/local_tracks_section.dart';
import 'package:playz/features/library/presentation/providers/local_library_provider.dart';
import 'package:playz/features/library/presentation/providers/library_sort_provider.dart';
import 'package:playz/features/library/domain/entities/track_sort_order.dart';
import 'package:playz/features/now_playing/presentation/providers/playback_provider.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});
  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  bool _searching = false;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final library = ref.watch(localLibraryProvider);
    final snapshot = library.asData?.value;
    final tracks = snapshot?.tracks ?? const <LocalTrack>[];
    final query = _searchController.text.trim().toLowerCase();
    final visibleTracks =
        (query.isEmpty
                ? tracks
                : tracks
                      .where(
                        (track) =>
                            '${track.title} ${track.artist} ${track.album}'
                                .toLowerCase()
                                .contains(query),
                      )
                      .toList())
            .toList();
    final sort =
        ref.watch(librarySortOrderProvider).asData?.value ??
        TrackSortOrder.titleAscending;
    visibleTracks.sort(sort.compare);
    final currentTrack = ref.watch(playbackQueueProvider).currentTrack;

    return PopScope<Object?>(
      canPop: !_searching,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _searching) {
          if (_searchFocus.hasFocus) {
            _searchFocus.unfocus();
          } else {
            _closeSearch();
          }
        }
      },
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshLibrary,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverAppBar(
                floating: true,
                snap: true,
                pinned: false,
                toolbarHeight: 64,
                titleSpacing: 22,
                backgroundColor: AppColors.canvas,
                surfaceTintColor: Colors.transparent,
                title: _LibraryHeader(
                  searching: _searching,
                  controller: _searchController,
                  focusNode: _searchFocus,
                  onSearch: _openSearch,
                  onCloseSearch: _closeSearch,
                  onQueryChanged: (_) => setState(() {}),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
                sliver: SliverList.list(
                  children: [
                    if (library.isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(36),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (library.hasError)
                      const _LibraryMessage(
                        icon: Icons.error_outline,
                        title: 'Couldn’t load your library',
                        detail:
                            'Check music access, then pull down to try again.',
                      )
                    else if (tracks.isEmpty)
                      const _LibraryMessage(
                        icon: Icons.album_outlined,
                        title: 'No songs found yet',
                        detail:
                            'Songs in your device music library will show up here.',
                      )
                    else if (visibleTracks.isEmpty)
                      _LibraryMessage(
                        icon: Icons.search_off_rounded,
                        title: 'No matches',
                        detail:
                            'No songs match “${_searchController.text.trim()}”.',
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Songs  ·  ${visibleTracks.length}',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              _TrackSortMenu(
                                selected: sort,
                                onSelected: (value) => ref
                                    .read(librarySortOrderProvider.notifier)
                                    .setSortOrder(value),
                              ),
                            ],
                          ),
                          LocalTracksSection(
                            tracks: visibleTracks,
                            currentTrackId: currentTrack?.id,
                            onTrackTap: _playTrack,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openSearch() {
    setState(() => _searching = true);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _searchFocus.requestFocus(),
    );
  }

  void _closeSearch() {
    _searchController.clear();
    _searchFocus.unfocus();
    setState(() => _searching = false);
  }

  Future<void> _playTrack(LocalTrack track) async {
    final tracks =
        ref.read(localLibraryProvider).asData?.value.tracks ??
        const <LocalTrack>[];
    try {
      await ref.read(playbackQueueProvider.notifier).playTrack(track, tracks);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'PlayZ couldn’t play this track. The file may no longer be available.',
          ),
        ),
      );
    }
  }

  Future<void> _refreshLibrary() async {
    try {
      await ref.read(localLibraryProvider.notifier).rescanLibrary();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PlayZ couldn’t refresh your library.')),
      );
    }
  }
}

class _TrackSortMenu extends StatelessWidget {
  const _TrackSortMenu({required this.selected, required this.onSelected});
  final TrackSortOrder selected;
  final ValueChanged<TrackSortOrder> onSelected;

  @override
  Widget build(BuildContext context) => MenuAnchor(
    alignmentOffset: const Offset(-188, 8),
    style: MenuStyle(
      backgroundColor: const WidgetStatePropertyAll(Color(0xFFFFFCF6)),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      elevation: const WidgetStatePropertyAll(8),
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 8)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    menuChildren: [
      for (final option in TrackSortOrder.values)
        SizedBox(
          width: 236,
          child: MenuItemButton(
            onPressed: () => onSelected(option),
            style: ButtonStyle(
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              foregroundColor: WidgetStatePropertyAll(
                selected == option ? AppColors.ink : AppColors.muted,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selected == option
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  size: 18,
                  color: selected == option ? AppColors.gold : AppColors.muted,
                ),
                const SizedBox(width: 12),
                Text(option.label),
              ],
            ),
          ),
        ),
    ],
    builder: (context, controller, child) => IconButton(
      tooltip: 'Sort songs',
      onPressed: () =>
          controller.isOpen ? controller.close() : controller.open(),
      icon: const Icon(Icons.tune_rounded),
    ),
  );
}

class _LibraryHeader extends StatelessWidget {
  const _LibraryHeader({
    required this.searching,
    required this.controller,
    required this.focusNode,
    required this.onSearch,
    required this.onCloseSearch,
    required this.onQueryChanged,
  });
  final bool searching;
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSearch;
  final VoidCallback onCloseSearch;
  final ValueChanged<String> onQueryChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: searching
              ? TextField(
                  key: const ValueKey('library-search'),
                  controller: controller,
                  focusNode: focusNode,
                  onChanged: onQueryChanged,
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    hintText: 'Search your music',
                    border: InputBorder.none,
                    isDense: true,
                  ),
                )
              : const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Your library',
                    key: ValueKey('library-title'),
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1,
                    ),
                  ),
                ),
        ),
      ),
      IconButton(
        onPressed: searching ? onCloseSearch : onSearch,
        tooltip: searching ? 'Close search' : 'Search library',
        icon: Icon(searching ? Icons.close_rounded : Icons.search_rounded),
      ),
    ],
  );
}

class _LibraryMessage extends StatelessWidget {
  const _LibraryMessage({
    required this.icon,
    required this.title,
    required this.detail,
  });
  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 18),
    child: Column(
      children: [
        Icon(icon, color: AppColors.gold, size: 34),
        const SizedBox(height: 14),
        Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 7),
        Text(
          detail,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.muted, height: 1.4),
        ),
      ],
    ),
  );
}
