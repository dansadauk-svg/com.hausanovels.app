import 'package:flutter/material.dart';

import 'placeholder_screen.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) => const PlaceholderScreen(
        icon: Icons.menu_book_rounded,
        title: 'Your Library',
        description: 'Purchased books, saved stories and reading progress will appear here.',
      );
}

