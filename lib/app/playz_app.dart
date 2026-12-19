import 'package:flutter/material.dart';
import 'package:playz/app/router.dart';
import 'package:playz/core/theme/app_theme.dart';

class PlayZApp extends StatelessWidget {
  const PlayZApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'PlayZ',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    routerConfig: appRouter,
  );
}
