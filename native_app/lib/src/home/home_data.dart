class CatalogueItem {
  const CatalogueItem({required this.id, required this.title, required this.cover, required this.subtitle, this.episodeCount = 0});
  final int id;
  final String title;
  final String cover;
  final String subtitle;
  final int episodeCount;
}

class ListeningProgress {
  const ListeningProgress({required this.bookTitle, required this.episodeTitle, required this.cover, required this.position, required this.duration});
  final String bookTitle;
  final String episodeTitle;
  final String cover;
  final int position;
  final int duration;
  double get fraction => duration <= 0 ? 0 : (position / duration).clamp(0, 1);
}

class HomeData {
  const HomeData({required this.books, required this.audiobooks, this.continueListening});
  final List<CatalogueItem> books;
  final List<CatalogueItem> audiobooks;
  final ListeningProgress? continueListening;

  factory HomeData.fromJson(Map<String, dynamic> json) {
    final progress = json['continue_listening'];
    return HomeData(
      books: (json['books'] as List<dynamic>? ?? const []).map((raw) {
        final item = raw as Map<String, dynamic>;
        return CatalogueItem(id: (item['id'] as num?)?.toInt() ?? 0, title: item['title'] as String? ?? '', cover: item['cover'] as String? ?? '', subtitle: item['author'] as String? ?? '');
      }).toList(),
      audiobooks: (json['audiobooks'] as List<dynamic>? ?? const []).map((raw) {
        final item = raw as Map<String, dynamic>;
        return CatalogueItem(id: (item['id'] as num?)?.toInt() ?? 0, title: item['title'] as String? ?? '', cover: item['cover'] as String? ?? '', subtitle: item['narrator'] as String? ?? '', episodeCount: (item['episode_count'] as num?)?.toInt() ?? 0);
      }).toList(),
      continueListening: progress is Map<String, dynamic>
          ? ListeningProgress(bookTitle: progress['book_title'] as String? ?? '', episodeTitle: progress['episode_title'] as String? ?? '', cover: progress['cover'] as String? ?? '', position: (progress['position'] as num?)?.toInt() ?? 0, duration: (progress['duration'] as num?)?.toInt() ?? 0)
          : null,
    );
  }
}

