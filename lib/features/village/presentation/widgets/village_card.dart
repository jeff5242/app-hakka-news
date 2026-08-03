import 'package:flutter/material.dart';

import '../../../../widgets/hakka_network_image.dart';
import '../../../news/domain/news_article.dart';

class VillageCard extends StatelessWidget {
  const VillageCard({
    super.key,
    required this.article,
    required this.onTap,
  });

  final NewsArticle article;
  final VoidCallback onTap;

  String? get _imageUrl {
    if (article.thumbnailUrl != null) return article.thumbnailUrl;

    // Extract second image from content if available, else first
    final matches = RegExp(r"""<img[^>]+src=["']([^"']+)["']""")
        .allMatches(article.content)
        .toList();
    if (matches.length >= 2) {
      return matches[1].group(1);
    } else if (matches.isNotEmpty) {
      return matches[0].group(1);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = _imageUrl;

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            if (imageUrl != null)
              HakkaNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                errorWidget: _buildPlaceholder(),
              )
            else
              _buildPlaceholder(),

            // Bottom gradient overlay
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.8),
                    ],
                  ),
                ),
                child: Text(
                  article.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    height: 1.4,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        color: Colors.grey[200],
        child: const Icon(
          Icons.landscape,
          color: Colors.grey,
          size: 40,
        ),
      ),
    );
  }
}
