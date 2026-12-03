import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../home/home_data.dart';
import '../home/home_provider.dart';
import '../theme/hn_theme.dart';
import '../widgets/section_heading.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(homeDataProvider);
    return result.when(
      loading: () => const _LoadingHome(),
      error: (error, _) => _HomeError(onRetry: () => ref.invalidate(homeDataProvider)),
      data: (data) => RefreshIndicator(
        onRefresh: () => ref.refresh(homeDataProvider.future),
        child: _HomeContent(data: data, onRefresh: () => ref.invalidate(homeDataProvider)),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.data, required this.onRefresh});
  final HomeData data;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      slivers: [
        SliverAppBar(
          floating: true,
          title: RichText(text: TextSpan(style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900), children: const [TextSpan(text: 'Hausa ', style: TextStyle(color: HnColors.text)), TextSpan(text: 'Novels', style: TextStyle(color: HnColors.gold))])),
          actions: [IconButton(onPressed: () {}, tooltip: 'Notifications', icon: const Icon(Icons.notifications_none_rounded))],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          sliver: SliverList.list(children: [
            const _HeroCard(),
            if (data.continueListening != null) ...[
              const SizedBox(height: 28),
              const SectionHeading(title: 'Continue listening', action: 'View all'),
              const SizedBox(height: 12),
              _ContinueListeningCard(progress: data.continueListening!),
            ],
            const SizedBox(height: 28),
            const SectionHeading(title: 'Audiobooks', action: 'View all'),
            const SizedBox(height: 12),
            if (data.audiobooks.isEmpty)
              const _EmptySection(icon: Icons.headphones_rounded, message: 'Audiobooks will appear here when published.')
            else
              SizedBox(height: 250, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: data.audiobooks.length, separatorBuilder: (_, __) => const SizedBox(width: 14), itemBuilder: (_, index) => _AudioBookCard(item: data.audiobooks[index]))),
            const SizedBox(height: 28),
            const SectionHeading(title: 'Books to read', action: 'View all'),
            const SizedBox(height: 12),
            if (data.books.isEmpty)
              const _EmptySection(icon: Icons.menu_book_rounded, message: 'Published reading books will appear here.')
            else
              SizedBox(height: 242, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: data.books.length, separatorBuilder: (_, __) => const SizedBox(width: 14), itemBuilder: (_, index) => _ReadingBookCard(item: data.books[index]))),
          ]),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard();
  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 238),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF123B31), Color(0xFF0C1426)]), border: Border.all(color: HnColors.outline)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.end, children: [
          const Text('READ • LISTEN • DISCOVER', style: TextStyle(color: HnColors.primary, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
          const SizedBox(height: 10),
          Text('Stories that stay\nwith you.', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900, height: 1.05)),
          const SizedBox(height: 14),
          FilledButton.icon(onPressed: () {}, icon: const Icon(Icons.explore_outlined), label: const Text('Explore stories')),
        ]),
      );
}

class _ContinueListeningCard extends StatelessWidget {
  const _ContinueListeningCard({required this.progress});
  final ListeningProgress progress;
  @override
  Widget build(BuildContext context) => Card(child: InkWell(borderRadius: BorderRadius.circular(20), onTap: () {}, child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
        _Cover(url: progress.cover, width: 76, height: 92, icon: Icons.headphones_rounded),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(progress.bookTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)), const SizedBox(height: 5), Text(progress.episodeTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: HnColors.muted)), const SizedBox(height: 12), LinearProgressIndicator(value: progress.fraction, minHeight: 5, borderRadius: BorderRadius.circular(8))])),
        const SizedBox(width: 12),
        const CircleAvatar(backgroundColor: HnColors.primary, child: Icon(Icons.play_arrow_rounded, color: HnColors.background)),
      ]))));
}

class _AudioBookCard extends StatelessWidget {
  const _AudioBookCard({required this.item});
  final CatalogueItem item;
  @override
  Widget build(BuildContext context) => SizedBox(width: 158, child: InkWell(borderRadius: BorderRadius.circular(20), onTap: () {}, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Stack(children: [
          _Cover(url: item.cover, width: 158, height: 174, icon: Icons.headphones_rounded),
          const Positioned(left: 10, top: 10, child: Chip(avatar: Icon(Icons.headphones_rounded, size: 15), label: Text('AUDIO'))),
          const Positioned(right: 10, bottom: 10, child: CircleAvatar(backgroundColor: HnColors.primary, child: Icon(Icons.play_arrow_rounded, color: HnColors.background))),
        ]),
        const SizedBox(height: 10),
        Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text('${item.episodeCount} audio ${item.episodeCount == 1 ? 'episode' : 'episodes'}', style: const TextStyle(color: HnColors.primary, fontSize: 12, fontWeight: FontWeight.w700)),
      ])));
}

class _ReadingBookCard extends StatelessWidget {
  const _ReadingBookCard({required this.item});
  final CatalogueItem item;
  @override
  Widget build(BuildContext context) => SizedBox(width: 142, child: InkWell(borderRadius: BorderRadius.circular(18), onTap: () {}, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Cover(url: item.cover, width: 142, height: 184, icon: Icons.menu_book_rounded),
        const SizedBox(height: 9),
        Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 3),
        Text(item.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: HnColors.muted, fontSize: 12)),
      ])));
}

class _Cover extends StatelessWidget {
  const _Cover({required this.url, required this.width, required this.height, required this.icon});
  final String url;
  final double width;
  final double height;
  final IconData icon;
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: url.isEmpty
            ? Container(width: width, height: height, color: HnColors.surfaceRaised, child: Icon(icon, size: 42, color: HnColors.gold))
            : CachedNetworkImage(imageUrl: url, width: width, height: height, fit: BoxFit.cover, fadeInDuration: const Duration(milliseconds: 180), placeholder: (_, __) => Container(color: HnColors.surfaceRaised), errorWidget: (_, __, ___) => Container(color: HnColors.surfaceRaised, child: Icon(icon, color: HnColors.gold))),
      );
}

class _LoadingHome extends StatelessWidget {
  const _LoadingHome();
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: CircularProgressIndicator()));
}

class _HomeError extends StatelessWidget {
  const _HomeError({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.cloud_off_rounded, size: 50, color: HnColors.muted), const SizedBox(height: 16), const Text('We could not load Hausa Novels.', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)), const SizedBox(height: 8), const Text('Check your connection and try again.', style: TextStyle(color: HnColors.muted)), const SizedBox(height: 20), FilledButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh_rounded), label: const Text('Try again'))]))));
}

class _EmptySection extends StatelessWidget {
  const _EmptySection({required this.icon, required this.message});
  final IconData icon;
  final String message;
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(22), child: Row(children: [Icon(icon, color: HnColors.muted), const SizedBox(width: 14), Expanded(child: Text(message, style: const TextStyle(color: HnColors.muted)))])));
}
