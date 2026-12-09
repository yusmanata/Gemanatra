import 'package:flutter/material.dart';

import '../../../core/models/news_item.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/dimens.dart';

class NewsCard extends StatelessWidget {
  const NewsCard({
    super.key,
    required this.news,
    required this.onListen,
    required this.speechSpeed,
    this.isSpeaking = false,
    this.onFavoriteToggle,
    this.showFavoriteButton = true,
    this.onTap,
  });

  final NewsItem news;
  final VoidCallback onListen;
  final double speechSpeed;
  final bool isSpeaking;
  final VoidCallback? onFavoriteToggle;
  final bool showFavoriteButton;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final dimens = Dimens.of(context);
    final hasFavoriteButton = showFavoriteButton && onFavoriteToggle != null;

    return Semantics(
      container: true,
      label:
          'Berita kategori ${news.category}, dipublikasikan ${news.timeAgo}. Judul: ${news.title}. ${isSpeaking ? 'Sedang dibacakan.' : 'Estimasi durasi dengar ${news.durationText(speechSpeed)}.'} Ketuk untuk membaca detail berita.',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(dimens.borderRadiusLarge),
          child: Padding(
            // Tombol favorit setinggi target sentuh sudah memberi jarak atas.
            padding: EdgeInsets.fromLTRB(
              dimens.cardPadding,
              hasFavoriteButton ? 0 : dimens.cardPadding,
              dimens.cardPadding,
              dimens.cardPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: dimens.spacingMedium,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  spacing: dimens.spacingSmall,
                  children: [
                    Expanded(
                      child: Text(
                        news.category.toUpperCase(),
                        style: textTheme.labelMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      news.timeAgo,
                      style: textTheme.bodyMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (hasFavoriteButton)
                      Semantics(
                        label: news.isFavorite
                            ? 'Hapus dari berita favorit'
                            : 'Simpan ke berita favorit',
                        button: true,
                        child: IconButton(
                          icon: Icon(
                            news.isFavorite
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_outline_rounded,
                            color: news.isFavorite
                                ? AppColors.primaryDark
                                : AppColors.textSecondary,
                            size: dimens.iconSizeMedium,
                          ),
                          onPressed: onFavoriteToggle,
                          padding: EdgeInsets.zero,
                          constraints: BoxConstraints(
                            minWidth: dimens.minTouchTarget,
                            minHeight: dimens.minTouchTarget,
                          ),
                          tooltip: news.isFavorite
                              ? 'Tersimpan di Favorit'
                              : 'Simpan ke Favorit',
                        ),
                      ),
                  ],
                ),
                Text(news.title, style: textTheme.titleMedium),
                ElevatedButton.icon(
                  onPressed: onListen,
                  icon: Icon(
                    isSpeaking ? Icons.stop_rounded : Icons.headphones_rounded,
                    size: dimens.iconSizeMedium,
                  ),
                  label: Text(
                    isSpeaking
                        ? 'Hentikan Pembacaan'
                        : 'Dengarkan Berita (${news.durationText(speechSpeed)})',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
