import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/router.dart';
import '../../../core/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/dimens.dart';

/// Pemutar mini di atas bar navigasi: menampilkan berita yang sedang dibacakan.
class NowPlayingBar extends StatelessWidget {
  const NowPlayingBar({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final speech = scope.speech;
    final textTheme = Theme.of(context).textTheme;
    final dimens = Dimens.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([speech, scope.news]),
      builder: (context, _) {
        final id = speech.speakingId;
        final news = id == null ? null : scope.news.findById(id);
        if (news == null) return const SizedBox.shrink();

        return Material(
          color: AppColors.surface,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Divider(),
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      button: true,
                      label:
                          'Sedang dibacakan: ${news.title}. Ketuk untuk membuka detail berita.',
                      child: InkWell(
                        onTap: () => Get.toNamed(AppRoutes.newsDetail(news.id)),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: dimens.minTouchTarget,
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: dimens.paddingScreenHorizontal,
                              vertical: dimens.spacingSmall,
                            ),
                            child: Row(
                              spacing: dimens.spacingMedium,
                              children: [
                                Container(
                                  width: dimens.minTouchTarget,
                                  height: dimens.minTouchTarget,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryLight,
                                    borderRadius: BorderRadius.circular(
                                      dimens.borderRadiusSmall,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.volume_up_rounded,
                                    color: AppColors.primaryDark,
                                    size: dimens.iconSizeMediumLarge,
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        news.title,
                                        style: textTheme.titleSmall,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        'Sedang dibacakan • ${news.category}',
                                        style: textTheme.bodyMedium,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: speech.stop,
                    tooltip: 'Hentikan pembacaan berita',
                    constraints: BoxConstraints(
                      minWidth: dimens.minTouchTarget,
                      minHeight: dimens.minTouchTarget,
                    ),
                    icon: Icon(
                      Icons.stop_rounded,
                      color: AppColors.textPrimary,
                      size: dimens.iconSizeLarge,
                    ),
                  ),
                  SizedBox(width: dimens.spacingSmall),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
