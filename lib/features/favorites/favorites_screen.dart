import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/router.dart';
import '../../core/app_scope.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/gemanatra_app_bar.dart';
import '../home/widgets/news_card.dart';
import 'widgets/favorite_empty_view.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dimens = Dimens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final scope = AppScope.of(context);
    final news = scope.news;
    final speech = scope.speech;
    final settings = scope.settings;

    return Scaffold(
      appBar: const GemanatraAppBar(
        title: 'Favorit',
        subtitle: 'Koleksi Berita Tersimpan',
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: dimens.maxContentWidth),
            child: ListenableBuilder(
              listenable: Listenable.merge([news, speech, settings]),
              builder: (context, _) {
                final favorites = news.favorites;
                if (favorites.isEmpty) {
                  return const FavoriteEmptyView();
                }

                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: dimens.paddingScreenHorizontal,
                    vertical: dimens.paddingScreenVertical,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: dimens.spacingMedium,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          '${favorites.length} Berita Tersimpan',
                          style: textTheme.titleMedium,
                        ),
                      ),
                      for (final item in favorites) ...[
                        NewsCard(
                          key: ValueKey(item.id),
                          news: item,
                          speechSpeed: settings.speechSpeed,
                          isSpeaking: speech.isSpeaking(item.id),
                          onListen: () =>
                              speech.toggle(item.id, item.spokenText),
                          onFavoriteToggle: () => news.toggleFavorite(item.id),
                          onTap: () =>
                              Get.toNamed(AppRoutes.newsDetail(item.id)),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
