import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playz/core/theme/app_theme.dart';
import 'package:playz/features/library/presentation/providers/local_library_provider.dart';
import 'package:playz/features/onboarding/presentation/screens/music_access_screen.dart';

class LibraryAccessGate extends ConsumerWidget {
  const LibraryAccessGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(localLibraryProvider);
    return library.when(
      loading: () => const _LaunchScreen(),
      error: (_, _) => const MusicAccessScreen(hasError: true),
      data: (snapshot) =>
          snapshot.permissionGranted ? child : const MusicAccessScreen(),
    );
  }
}

class _LaunchScreen extends StatelessWidget {
  const _LaunchScreen();
  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: AppColors.canvas,
    body: Center(
      child: Text(
        'PlayZ',
        style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
      ),
    ),
  );
}
