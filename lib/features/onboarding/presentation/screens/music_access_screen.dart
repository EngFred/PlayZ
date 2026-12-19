import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playz/core/theme/app_theme.dart';
import 'package:playz/features/library/presentation/providers/local_library_provider.dart';

class MusicAccessScreen extends ConsumerWidget {
  const MusicAccessScreen({super.key, this.hasError = false});
  final bool hasError;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(localLibraryProvider).isLoading;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(26, 18, 26, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Wordmark(),
              const Spacer(flex: 2),
              const _RecordArtwork(),
              const SizedBox(height: 38),
              const Text(
                'YOUR MUSIC. YOUR SPACE.',
                style: TextStyle(
                  color: AppColors.gold,
                  fontSize: 10,
                  letterSpacing: 1.8,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 13),
              Text(
                'Every song,\nright where it belongs.',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.08,
                  letterSpacing: -1.1,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'PlayZ finds music in your device library and brings your collection together in one place.',
                style: TextStyle(
                  color: AppColors.muted,
                  height: 1.55,
                  fontSize: 15,
                ),
              ),
              if (hasError) ...[
                const SizedBox(height: 14),
                const Text(
                  'PlayZ couldn’t check music access. Tap below to retry.',
                  style: TextStyle(color: Color(0xFF9B4A3C), fontSize: 13),
                ),
              ],
              const Spacer(flex: 2),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          try {
                            await ref
                                .read(localLibraryProvider.notifier)
                                .requestAccessAndLoad();
                            if (!context.mounted) return;
                            final snapshot = ref
                                .read(localLibraryProvider)
                                .asData
                                ?.value;
                            if (snapshot?.permissionGranted != true) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Music access is needed to show your library.',
                                  ),
                                ),
                              );
                            }
                          } catch (_) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'PlayZ couldn’t load your music library. Try again.',
                                ),
                              ),
                            );
                          }
                        },
                  child: isLoading
                      ? const SizedBox.square(
                          dimension: 21,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          'Find my music',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  'Your music stays on your device.',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();
  @override
  Widget build(BuildContext context) => const Row(
    children: [
      Text(
        'Play',
        style: TextStyle(
          fontSize: 23,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.3,
          color: AppColors.ink,
        ),
      ),
      Text(
        'Z',
        style: TextStyle(
          fontSize: 23,
          fontWeight: FontWeight.w800,
          color: AppColors.gold,
        ),
      ),
    ],
  );
}

class _RecordArtwork extends StatelessWidget {
  const _RecordArtwork();
  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      width: 208,
      height: 208,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF252421),
            ),
          ),
          Container(
            width: 174,
            height: 174,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: .12),
                width: 1,
              ),
            ),
          ),
          Container(
            width: 136,
            height: 136,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: .12),
                width: 1,
              ),
            ),
          ),
          Container(
            width: 96,
            height: 96,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.gold,
            ),
          ),
          Container(
            width: 13,
            height: 13,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFF8F7F4),
            ),
          ),
        ],
      ),
    ),
  );
}
