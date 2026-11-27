import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/providers.dart';
import 'design_system/design_system.dart';
import 'features/gallery/gallery_screen.dart';

GoRouter buildRouter({required bool isDev}) => GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) =>
          isDev ? const GalleryScreen() : const _PlaceholderHome(),
    ),
  ],
);

class ReLifeApp extends ConsumerStatefulWidget {
  const ReLifeApp({super.key});

  @override
  ConsumerState<ReLifeApp> createState() => _ReLifeAppState();
}

class _ReLifeAppState extends ConsumerState<ReLifeApp> {
  late final GoRouter _router = buildRouter(
    isDev: ref.read(appEnvProvider).isDev,
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'ReLife',
      debugShowCheckedModeBanner: false,
      theme: buildReTheme(),
      routerConfig: _router,
    );
  }
}

class _PlaceholderHome extends StatelessWidget {
  const _PlaceholderHome();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: Text('ReLife', style: ReText.h1)),
  );
}
