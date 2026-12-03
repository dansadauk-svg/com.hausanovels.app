import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth/auth_controller.dart';
import 'navigation/app_shell.dart';
import 'providers.dart';
import 'theme/hn_theme.dart';

class HausaNovelsApp extends ConsumerWidget {
  const HausaNovelsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(authControllerProvider.select((state) => state.status));
    return MaterialApp(
      title: 'Hausa Novels',
      debugShowCheckedModeBanner: false,
      theme: HnTheme.dark,
      home: status == AuthStatus.checking ? const _StartupScreen() : const AppShell(),
    );
  }
}

class _StartupScreen extends StatelessWidget {
  const _StartupScreen();
  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.auto_stories_rounded, size: 58, color: HnColors.gold), SizedBox(height: 22), CircularProgressIndicator()])),
      );
}

