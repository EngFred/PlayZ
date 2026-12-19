import 'package:go_router/go_router.dart';
import 'package:playz/features/library/presentation/screens/library_screen.dart';
import 'package:playz/features/search/presentation/screens/search_screen.dart';
import 'package:playz/app/playz_shell.dart';
import 'package:playz/app/components/library_access_gate.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (_, _, child) =>
          LibraryAccessGate(child: PlayZShell(child: child)),
      routes: [
        GoRoute(
          path: '/',
          name: 'library',
          builder: (_, _) => const LibraryScreen(),
        ),
        GoRoute(
          path: '/search',
          name: 'search',
          builder: (_, _) => const SearchScreen(),
        ),
      ],
    ),
  ],
);
