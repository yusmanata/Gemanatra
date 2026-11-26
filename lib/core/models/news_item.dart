/// Model domain immutable untuk artikel berita.
/// Mengikuti aturan AGENTS.md (immutable model, no public setters).
class NewsItem {
  const NewsItem({
    required this.id,
    required this.category,
    required this.title,
    required this.timeAgo,
    required this.wordCount,
    this.author = 'Redaksi Gemanatra',
    this.content = '',
    this.publishedAt,
    this.isFavorite = false,
  });

  factory NewsItem.fromGuardian(Map<String, dynamic> json, String category) {
    final fields = json['fields'] as Map<String, dynamic>? ?? const {};
    final body = _htmlToParagraphs(fields['body'] as String? ?? '');
    final title = json['webTitle'] as String? ?? '';
    final published = DateTime.tryParse(
      json['webPublicationDate'] as String? ?? '',
    );

    return NewsItem(
      // Id Guardian berisi '/', diganti agar aman sebagai segmen path GetX.
      id: (json['id'] as String).replaceAll('/', '~'),
      category: category,
      title: title,
      timeAgo: _timeAgo(published),
      wordCount: _countWords(title) + _countWords(body),
      author: (fields['byline'] as String?)?.trim().isNotEmpty ?? false
          ? fields['byline'] as String
          : 'The Guardian',
      content: body,
      publishedAt: published,
    );
  }

  factory NewsItem.fromJson(Map<String, dynamic> json) {
    final published = DateTime.tryParse(json['publishedAt'] as String? ?? '');
    final content = json['content'] as String;
    final title = json['title'] as String;
    return NewsItem(
      id: json['id'] as String,
      category: json['category'] as String,
      title: title,
      timeAgo: _timeAgo(published),
      wordCount: _countWords(title) + _countWords(content),
      author: json['author'] as String,
      content: content,
      publishedAt: published,
      isFavorite: true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'category': category,
    'title': title,
    'author': author,
    'content': content,
    'publishedAt': publishedAt?.toIso8601String(),
  };

  // bodyText Guardian tanpa pemisah paragraf, jadi memakai HTML `body` lalu dipecah per </p>.
  static String _htmlToParagraphs(String html) {
    final text = html
        .replaceAll(RegExp(r'<(figure|aside)[\s\S]*?</(figure|aside)>'), '')
        .replaceAll(RegExp(r'</(p|h\d|li|blockquote)>|<br\s*/?>'), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&amp;', '&');
    return text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .join('\n\n');
  }

  static const _wordsPerMinute = 150;

  static int _countWords(String text) =>
      text.trim().isEmpty ? 0 : text.trim().split(RegExp(r'\s+')).length;

  static String _timeAgo(DateTime? time) {
    if (time == null) return '';
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes.clamp(1, 59)} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    return '${diff.inDays} hari lalu';
  }

  final String id;
  final String category;
  final String title;
  final String timeAgo;
  final int wordCount;
  final String author;
  final String content;
  final DateTime? publishedAt;
  final bool isFavorite;

  // Perkiraan durasi dengar: mesin suara membaca sekitar 150 kata per menit pada kecepatan normal.
  String durationText(double speed) {
    final minutes = (wordCount / (_wordsPerMinute * speed)).ceil().clamp(1, 99);
    return '$minutes Menit';
  }

  String get spokenText => '$title\n$author\n$content';

  NewsItem copyWith({
    String? id,
    String? category,
    String? title,
    String? timeAgo,
    int? wordCount,
    String? author,
    String? content,
    DateTime? publishedAt,
    bool? isFavorite,
  }) {
    return NewsItem(
      id: id ?? this.id,
      category: category ?? this.category,
      title: title ?? this.title,
      timeAgo: timeAgo ?? this.timeAgo,
      wordCount: wordCount ?? this.wordCount,
      author: author ?? this.author,
      content: content ?? this.content,
      publishedAt: publishedAt ?? this.publishedAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
