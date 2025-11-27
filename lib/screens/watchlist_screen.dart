import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/watchlist_service.dart';
import '../services/tmdb_service.dart';
import '../services/api_config.dart';
import '../widgets/loading_widget.dart';
import 'movie_details_screen.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const WatchlistScreenContent(),
    );
  }
}

class WatchlistScreenContent extends StatefulWidget {
  const WatchlistScreenContent({super.key});

  @override
  State<WatchlistScreenContent> createState() => _WatchlistScreenContentState();
}

class _WatchlistScreenContentState extends State<WatchlistScreenContent> {
  final WatchlistService _watchlistService = WatchlistService();
  final TmdbService _tmdbService = TmdbService();
  
  String _selectedFilter = 'Tous';
  bool _isLoading = true;
  List<Map<String, dynamic>> _watchlistMovies = [];

  @override
  void initState() {
    super.initState();
    _loadWatchlist();
  }

  Future<void> _loadWatchlist() async {
    setState(() => _isLoading = true);
    
    try {
      final movieIds = await _watchlistService.getWatchlist();
      final List<Map<String, dynamic>> movies = [];
      
      for (final id in movieIds) {
        try {
          final details = await _tmdbService.getMovieDetails(id);
          final rating = await _watchlistService.getMovieRating(id);
          movies.add({
            ...details,
            'user_rating': rating,
          });
        } catch (e) {
        }
      }
      
      setState(() {
        _watchlistMovies = movies;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _removeFromWatchlist(int movieId) async {
    await _watchlistService.toggleWatchlist(movieId);
    _loadWatchlist();
    
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Retiré de votre liste'),
        backgroundColor: AppTheme.primaryAccent,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Text(
                    'Ma Liste',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.sort, color: AppTheme.textPrimary),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Films et séries que vous voulez regarder plus tard.',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildFilters(),
          const SizedBox(height: 16),
          Expanded(
            child: _isLoading 
                ? const LoadingWidget(message: 'Chargement de votre liste...')
                : _watchlistMovies.isEmpty 
                    ? _buildEmptyState() 
                    : _buildWatchlist(),
          ),
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }

  Widget _buildFilters() {
    final filters = ['Tous', 'Films', 'Séries', 'Non vus'];
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedFilter == filters[index];
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedFilter = filters[index];
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? LinearGradient(
                        colors: [AppTheme.primaryAccent, AppTheme.secondaryAccent],
                      )
                    : null,
                color: isSelected ? null : AppTheme.surfaceCardBackground,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                filters[index],
                style: TextStyle(
                  color: isSelected ? Colors.white : AppTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryAccent.withValues(alpha: 0.1),
                    AppTheme.secondaryAccent.withValues(alpha: 0.1),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.bookmark_outline,
                size: 80,
                color: AppTheme.primaryAccent,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Votre liste est vide',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Commencez à explorer et ajoutez des films!',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 15,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWatchlist() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.65,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _watchlistMovies.length,
      itemBuilder: (context, index) {
        final movie = _watchlistMovies[index];
        final posterPath = movie['poster_path'];
        final title = movie['title'] ?? 'Sans titre';
        final voteAverage = movie['vote_average'] ?? 0.0;
        final userRating = movie['user_rating'];
        final movieId = movie['id'];
        
        return GestureDetector(
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MovieDetailsScreen(movieId: movieId),
              ),
            );
            _loadWatchlist();
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Container(
                    height: 220,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: AppTheme.surfaceCardBackground,
                      image: posterPath != null
                          ? DecorationImage(
                              image: NetworkImage(
                                ApiConfig.getImageUrl(posterPath, size: ApiConfig.posterSizeSmall),
                              ),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: posterPath == null
                        ? const Center(
                            child: Icon(Icons.movie, size: 40, color: AppTheme.textSecondary),
                          )
                        : null,
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => _removeFromWatchlist(movieId),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.bookmark,
                          color: AppTheme.primaryAccent,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  if (userRating != null)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.star, color: Colors.amber[600], size: 14),
                            const SizedBox(width: 4),
                            Text(
                              userRating.toInt().toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.star, color: Colors.amber[600], size: 14),
                  const SizedBox(width: 4),
                  Text(
                    voteAverage.toStringAsFixed(1),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
