import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'screens/compose_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

final _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (_, __) => const HomeScreen(),
      routes: [
        GoRoute(
          path: 'compose',
          builder: (_, __) => const ComposeScreen(),
        ),
        GoRoute(
          path: 'rant/:id',
          builder: (_, state) => DetailScreen(
            id: state.pathParameters['id']!,
            promptMoodAfter: state.extra == true,
          ),
        ),
      ],
    ),
  ],
);

class PocketRantApp extends StatelessWidget {
  const PocketRantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'PocketRant',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: _router,
    );
  }
}
