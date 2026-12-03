import 'package:flutter/material.dart';

import 'placeholder_screen.dart';

class AudioScreen extends StatelessWidget {
  const AudioScreen({super.key});

  @override
  Widget build(BuildContext context) => const PlaceholderScreen(
        icon: Icons.headphones_rounded,
        title: 'Audiobooks',
        description: 'Browse audiobooks, resume listening and play episodes in the background.',
      );
}

