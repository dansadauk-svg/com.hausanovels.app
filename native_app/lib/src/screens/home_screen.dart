import 'package:flutter/material.dart';

import '../theme/hn_theme.dart';
import '../widgets/section_heading.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          title: RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
              children: const [
                TextSpan(text: 'Hausa ', style: TextStyle(color: HnColors.text)),
                TextSpan(text: 'Novels', style: TextStyle(color: HnColors.gold)),
              ],
            ),
          ),
          actions: [
            IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded)),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          sliver: SliverList.list(
            children: [
              Container(
                height: 210,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF123B31), Color(0xFF0C1426)],
                  ),
                  border: Border.all(color: HnColors.outline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Text('READ • LISTEN • DISCOVER', style: TextStyle(color: HnColors.primary, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                    const SizedBox(height: 10),
                    Text('Stories that stay\nwith you.', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900, height: 1.05)),
                    const SizedBox(height: 14),
                    FilledButton.icon(onPressed: () {}, icon: const Icon(Icons.explore_outlined), label: const Text('Explore stories')),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              const SectionHeading(title: 'Continue listening', action: 'View all'),
              const SizedBox(height: 12),
              const _ContinueListeningCard(),
              const SizedBox(height: 28),
              const SectionHeading(title: 'Audiobooks', action: 'View all'),
              const SizedBox(height: 12),
              SizedBox(
                height: 245,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: 4,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (_, index) => _AudioBookCard(index: index),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ContinueListeningCard extends StatelessWidget {
  const _ContinueListeningCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 76,
              height: 92,
              decoration: BoxDecoration(color: HnColors.surfaceRaised, borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.auto_stories_rounded, color: HnColors.gold, size: 34),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Rayuwa da Kaddara', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  SizedBox(height: 5),
                  Text('Episode 12 • 18 min left', style: TextStyle(color: HnColors.muted)),
                  SizedBox(height: 12),
                  LinearProgressIndicator(value: .42, minHeight: 5, borderRadius: BorderRadius.all(Radius.circular(8))),
                ],
              ),
            ),
            const SizedBox(width: 12),
            IconButton.filled(onPressed: null, icon: const Icon(Icons.play_arrow_rounded)),
          ],
        ),
      ),
    );
  }
}

class _AudioBookCard extends StatelessWidget {
  const _AudioBookCard({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 158,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 174,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(colors: [Colors.green.shade900, HnColors.surfaceRaised]),
            ),
            child: const Stack(
              children: [
                Center(child: Icon(Icons.headphones_rounded, size: 52, color: HnColors.gold)),
                Positioned(left: 10, top: 10, child: Chip(label: Text('AUDIO'))),
                Positioned(right: 10, bottom: 10, child: CircleAvatar(backgroundColor: HnColors.primary, child: Icon(Icons.play_arrow_rounded, color: HnColors.background))),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text('Hausa Audiobook ${index + 1}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          const Text('12 audio episodes', style: TextStyle(color: HnColors.primary, fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

