import 'package:flutter/material.dart';

import '../theme/hn_theme.dart';

class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({required this.icon, required this.title, required this.description, super.key});

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900))),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(radius: 28, backgroundColor: HnColors.primary.withValues(alpha: .14), child: Icon(icon, color: HnColors.primary, size: 30)),
                const SizedBox(height: 22),
                Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                Text(description, style: const TextStyle(color: HnColors.muted, height: 1.5)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

