import 'package:flutter/material.dart';
import '../models/news_article.dart';
import '../theme/app_theme.dart';

class NewsMiniCard extends StatelessWidget {
  final NewsArticle? article;
  final VoidCallback onTap;
  final VoidCallback onViewAll;

  const NewsMiniCard({
    super.key,
    this.article,
    required this.onTap,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final topArticle = article ?? NewsArticle.sampleArticles.first;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: Container(
        height: 200,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: RadialGradient(
            center: const Alignment(-0.35, -0.6),
            radius: 1.35,
            colors: [
              topArticle.accentColor.withValues(alpha: 0.24),
              const Color(0xFF13141A),
              const Color(0xFF090A0E),
            ],
          ),
          border: Border.all(
            color: topArticle.accentColor.withValues(alpha: 0.32),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: topArticle.accentColor.withValues(alpha: 0.12),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Шапка: Иконка + LIVE индикатор + время чтения
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: topArticle.accentColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        topArticle.icon,
                        color: topArticle.accentColor,
                        size: 14,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444).withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: const Color(0xFFEF4444).withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 4.5,
                            height: 4.5,
                            decoration: const BoxDecoration(
                              color: Color(0xFFEF4444),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'LIVE',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFEF4444),
                              letterSpacing: 0.5,
                              fontFamily: AppFonts.ui,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Text(
                  topArticle.readTime,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textDim,
                    fontFamily: AppFonts.ui,
                  ),
                ),
              ],
            ),

            // Заголовок новости и краткое описание
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  topArticle.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.28,
                    fontFamily: AppFonts.ui,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  topArticle.summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.65),
                    height: 1.35,
                    fontFamily: AppFonts.ui,
                  ),
                ),
              ],
            ),

            // Футер: Источник и переход ко всем новостям
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    topArticle.source,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: Colors.white54,
                      fontFamily: AppFonts.ui,
                    ),
                  ),
                ),
                InkWell(
                  onTap: onViewAll,
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Text(
                          'Все',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.blueGlow,
                            fontFamily: AppFonts.ui,
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 10,
                          color: AppColors.blueGlow,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
