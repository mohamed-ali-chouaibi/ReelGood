import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/tmdb_service.dart';
import '../services/api_config.dart';
import '../models/movie.dart';
import 'movie_details_screen.dart';
import 'search_screen.dart';
import 'filter_sort_screen.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: ExploreScreenContent(),
    );
  }
}

class ExploreScreenContent extends StatefulWidget {
  const ExploreScreenContent({super.key});

  @override
  State<ExploreScreenContent> createState() => _ExploreScreenContentState();
}

class _ExploreScreenContentState extends State<ExploreScreenContent> {
  final TmdbService _tmdbService = TmdbService();
  String _selectedCategory = 'Tous';
  List<Movie> _movies = [];
  bool _isLoading = true;
  
  final Map<String, int> _genreIds = {
    'Tous': 0,
    'Action': 28,
    'Comédie': 35,
    'Drame': 18,
    'Horreur': 27,
    'Science-Fiction': 878,
    'Romance': 10749,
    'Thriller': 53,
    'Animation': 16,
    'Documentaire': 99,
    'Aventure': 12,
    'Fantaisie': 14,
  };

  final List<Map<String, dynamic>> _categories = [
    {'name': 'Tous', 'icon': Icons.grid_view},
    {'name': 'Action', 'icon': Icons.local_fire_department},
    {'name': 'Comédie', 'icon': Icons.sentiment_very_satisfied},
    {'name': 'Drame', 'icon': Icons.theater_comedy},
    {'name': 'Horreur', 'icon': Icons.nightlight},
    {'name': 'Science-Fiction', 'icon': Icons.rocket_launch},
    {'name': 'Romance', 'icon': Icons.favorite},
    {'name': 'Thriller', 'icon': Icons.psychology},
    {'name': 'Animation', 'icon': Icons.animation},
    {'name': 'Documentaire', 'icon': Icons.movie_filter},
    {'name': 'Aventure', 'icon': Icons.explore},
    {'name': 'Fantaisie', 'icon': Icons.auto_awesome},
  ];

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }
  
  Future<void> _loadMovies() async {
    try {
      setState(() => _isLoading = true);
      
      final genreId = _genreIds[_selectedCategory] ?? 0;
      final movies = genreId == 0
          ? await _tmdbService.getPopularMovies()
          : await _tmdbService.getMoviesByGenre(genreId);
      
      setState(() {
        _movies = movies;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              backgroundColor: AppTheme.primaryBackground,
              elevation: 0,
              title: const Text(
                'Explorer',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.tune, color: AppTheme.textPrimary),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const FilterSortScreen()),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.search, color: AppTheme.textPrimary),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const SearchScreen()),
                    );
                  },
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Parcourir par genre',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildCategoryTabs(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.65,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (_isLoading || _movies.isEmpty) {
                      return Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: AppTheme.surfaceCardBackground,
                        ),
                      );
                    }
                    return _buildMovieCard(context, _movies[index]);
                  },
                  childCount: _isLoading ? 20 : _movies.length,
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: 24),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = _selectedCategory == category['name'];
          
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategory = category['name'];
              });
              _loadMovies();
            },
            child: Container(
              width: 90,
              margin: const EdgeInsets.only(right: 12),
              child: Column(
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? LinearGradient(
                              colors: [
                                AppTheme.primaryAccent,
                                AppTheme.secondaryAccent,
                              ],
                            )
                          : null,
                      color: isSelected ? null : AppTheme.surfaceCardBackground,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppTheme.primaryAccent.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: Icon(
                      category['icon'],
                      color: isSelected ? Colors.white : AppTheme.primaryAccent,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    category['name'],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                      color: isSelected ? AppTheme.primaryAccent : AppTheme.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMovieCard(BuildContext context, Movie movie) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => MovieDetailsScreen(movieId: movie.id)),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 220,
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
            child: Stack(
              children: [
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.bookmark_outline,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            movie.title,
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
                movie.rating,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              if (movie.year.isNotEmpty) ...[
                const SizedBox(width: 8),
                Text(
                  movie.year,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
