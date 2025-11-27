import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/movie.dart';
import '../services/api_config.dart';

class MovieCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback? onTap;
  final double width;
  final double height;

  const MovieCard({
    super.key,
    required this.movie,
    this.onTap,
    this.width = 130,
    this.height = 180,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: height,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: AppTheme.surfaceCardBackground,
                image: movie.posterPath != null
                    ? DecorationImage(
                        image: NetworkImage(
                          ApiConfig.getImageUrl(movie.posterPath, size: ApiConfig.posterSizeMedium),
                        ),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: movie.posterPath == null
                  ? const Center(
                      child: Icon(Icons.movie, size: 40, color: AppTheme.textSecondary),
                    )
                  : null,
            ),
            const SizedBox(height: 8),
            Text(
              movie.title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.star, color: Colors.amber[600], size: 14),
                const SizedBox(width: 4),
                Text(
                  movie.rating,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                if (movie.year.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Text(
                    movie.year,
                    style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
