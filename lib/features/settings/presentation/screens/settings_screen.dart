import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playz/core/theme/app_theme.dart';
import 'package:playz/features/library/presentation/providers/local_library_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(localLibraryProvider).asData?.value;
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go('/');
      },
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
          children: [
            Text(
              'Settings',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'MUSIC LIBRARY',
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 1.3,
                color: AppColors.muted,
                fontWeight: FontWeight.w700,
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.library_music_outlined),
              title: const Text('Device music access'),
              subtitle: Text(
                library?.permissionGranted == true
                    ? 'Access is on'
                    : 'Access is off',
              ),
              trailing: const Icon(
                Icons.check_circle_outline,
                color: AppColors.gold,
              ),
            ),
            const Divider(),
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.info_outline),
              title: Text('About PlayZ'),
              subtitle: Text('Offline music, made personal.'),
            ),
          ],
        ),
      ),
    );
  }
}
