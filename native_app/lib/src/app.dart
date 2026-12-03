import 'package:flutter/material.dart';

import 'navigation/app_shell.dart';
import 'theme/hn_theme.dart';

class HausaNovelsApp extends StatelessWidget {
  const HausaNovelsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hausa Novels',
      debugShowCheckedModeBanner: false,
      theme: HnTheme.dark,
      home: const AppShell(),
    );
  }
}

