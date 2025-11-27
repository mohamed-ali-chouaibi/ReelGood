import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../services/tmdb_service.dart';
import '../services/api_config.dart';
import '../services/watchlist_service.dart';
import '../services/local_movie_service.dart';
import '../models/movie.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';
import 'video_player_screen.dart';

class MovieDetailsScreen extends StatefulWidget {
  final int movieId;
  
  const MovieDetailsScreen({super.key, required this.movieId});

  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen> {
  final TmdbService _tmdbService = TmdbService();
  final WatchlistService _watchlistService = WatchlistService();
  bool _isInWatchlist = false;
  double _userRating = 0;
  bool _isLoading = true;
  String? _error;
  
  Map<String, dynamic>? _movieDetails;
  List<Movie> _similarMovies = [];
  List<Map<String, dynamic>> _cast = [];
  List<Map<String, dynamic>> _reviews = [];
  List<Map<String, dynamic>> _videos = [];

  @override
  void initState() {
    super.initState();
    _loadMovieDetails();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final isInWatchlist = await _watchlistService.isInWatchlist(widget.movieId);
    final rating = await _watchlistService.getMovieRating(widget.movieId);
    
    setState(() {
      _isInWatchlist = isInWatchlist;
      _userRating = rating ?? 0;
    });
  }

  Future<void> _loadMovieDetails() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final results = await Future.wait([
        _tmdbService.getMovieDetails(widget.movieId),
        _tmdbService.getSimilarMovies(widget.movieId),
        _tmdbService.getMovieCredits(widget.movieId),
        _tmdbService.getMovieReviews(widget.movieId),
        _tmdbService.getMovieVideos(widget.movieId),
      ]);

      setState(() {
        _movieDetails = results[0] as Map<String, dynamic>;
        _similarMovies = results[1] as List<Movie>;
        _cast = results[2] as List<Map<String, dynamic>>;
        _reviews = results[3] as List<Map<String, dynamic>>;
        _videos = results[4] as List<Map<String, dynamic>>;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleWatchlist() async {
    final newState = await _watchlistService.toggleWatchlist(widget.movieId);
    setState(() {
      _isInWatchlist = newState;
    });
    
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          newState ? 'Ajouté à votre liste' : 'Retiré de votre liste',
        ),
        backgroundColor: AppTheme.primaryAccent,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _playTrailer() async {
    if (_videos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aucune bande-annonce disponible'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final trailer = _videos.firstWhere(
      (video) => video['type'] == 'Trailer' && video['site'] == 'YouTube',
      orElse: () => _videos.first,
    );

    final youtubeKey = trailer['key'];
    if (youtubeKey != null) {
      final url = Uri.parse('https://www.youtube.com/watch?v=$youtubeKey');
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Impossible d\'ouvrir la bande-annonce'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _watchMovie() async {
    final movieTitle = _movieDetails?['title'] ?? '';
    
    if (LocalMovieService.hasLocalMovie(movieTitle)) {
      final videoPath = await LocalMovieService.getLocalMoviePath(movieTitle);
      
      if (videoPath != null) {
        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VideoPlayerScreen(
              videoPath: videoPath,
              movieTitle: movieTitle,
              isAsset: false,
            ),
          ),
        );
      } else {
        if (!mounted) return;
        final moviesDir = await LocalMovieService.getMoviesDirectory();
        final fileName = LocalMovieService.getLocalMovieFileName(movieTitle);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Film non trouvé.\nPlacez "$fileName" dans:\n$moviesDir\nou\n/storage/emulated/0/Movies/ReelGood/'
            ),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Film "$movieTitle" non disponible localement'),
          backgroundColor: AppTheme.secondaryAccent,
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'OK',
            textColor: Colors.white,
            onPressed: () {},
          ),
        ),
      );
    }
  }

  Future<void> _shareMovie() async {
    final title = _movieDetails?['title'] ?? 'Film';
    final movieUrl = 'https://www.themoviedb.org/movie/${widget.movieId}';
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Partager: $title\n$movieUrl'),
        backgroundColor: AppTheme.primaryAccent,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppTheme.primaryBackground,
        body: const LoadingWidget(message: 'Chargement des détails...'),
      );
    }

    if (_error != null || _movieDetails == null) {
      return Scaffold(
        backgroundColor: AppTheme.primaryBackground,
        body: ErrorDisplayWidget(
          message: _error,
          onRetry: _loadMovieDetails,
        ),
      );
    }
    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: AppTheme.primaryAccent,
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            actions: [
              Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const Icon(Icons.share, color: Colors.white),
                  onPressed: _shareMovie,
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (_movieDetails!['backdrop_path'] != null)
                    Image.network(
                      ApiConfig.getImageUrl(_movieDetails!['backdrop_path'], size: ApiConfig.backdropSize),
                      fit: BoxFit.cover,
                    )
                  else
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.primaryAccent.withValues(alpha: 0.5),
                            AppTheme.secondaryAccent.withValues(alpha: 0.5),
                          ],
                        ),
                      ),
                    ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.7),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _movieDetails!['title'] ?? 'Titre du Film',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (_movieDetails!['release_date'] != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryAccent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _movieDetails!['release_date'].toString().split('-')[0],
                            style: const TextStyle(
                              color: AppTheme.primaryAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (_movieDetails!['runtime'] != null) ...[
                        Text(
                          '${_movieDetails!['runtime']} min',
                          style: const TextStyle(color: AppTheme.textSecondary),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Icon(Icons.star, color: Colors.amber[600], size: 18),
                      const SizedBox(width: 4),
                      Text(
                        (_movieDetails!['vote_average'] ?? 0).toStringAsFixed(1),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _buildActionButton(
                          icon: _isInWatchlist ? Icons.bookmark : Icons.bookmark_outline,
                          label: _isInWatchlist ? 'Dans ma liste' : 'Ajouter à ma liste',
                          onPressed: _toggleWatchlist,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildActionButton(
                          icon: Icons.star_outline,
                          label: 'Noter',
                          onPressed: () => _showRatingDialog(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildGradientButton(
                          icon: Icons.play_arrow,
                          label: 'Bande-annonce',
                          onPressed: _playTrailer,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildGradientButton(
                          icon: Icons.play_circle_outline,
                          label: 'Regarder',
                          onPressed: _watchMovie,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Synopsis',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _movieDetails!['overview'] ?? 'Aucun synopsis disponible.',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      height: 1.5,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Distribution',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildCastList(),
                  const SizedBox(height: 24),
                  const Text(
                    'Vous aimerez aussi',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildSimilarMovies(),
                  const SizedBox(height: 24),
                  const Text(
                    'Détails',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildDetailsSection(),
                  const SizedBox(height: 24),
                  const Text(
                    'Avis des utilisateurs',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildReviews(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: BorderSide(color: AppTheme.primaryAccent.withValues(alpha: 0.3)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        foregroundColor: AppTheme.primaryAccent,
      ),
    );
  }

  Widget _buildGradientButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryAccent, AppTheme.secondaryAccent],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryAccent.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildCastList() {
    if (_cast.isEmpty) {
      return const Text(
        'Aucune information sur la distribution disponible.',
        style: TextStyle(color: AppTheme.textSecondary),
      );
    }

    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _cast.length > 10 ? 10 : _cast.length,
        itemBuilder: (context, index) {
          final actor = _cast[index];
          final profilePath = actor['profile_path'];
          
          return Container(
            width: 90,
            margin: const EdgeInsets.only(right: 12),
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.surfaceCardBackground,
                    image: profilePath != null
                        ? DecorationImage(
                            image: NetworkImage(
                              ApiConfig.getImageUrl(profilePath, size: ApiConfig.profileSize),
                            ),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: profilePath == null
                      ? const Icon(Icons.person, size: 40, color: AppTheme.textSecondary)
                      : null,
                ),
                const SizedBox(height: 8),
                Text(
                  actor['name'] ?? 'Acteur',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  actor['character'] ?? 'Rôle',
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSimilarMovies() {
    if (_similarMovies.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 180,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _similarMovies.length > 10 ? 10 : _similarMovies.length,
        itemBuilder: (context, index) {
          final movie = _similarMovies[index];
          return GestureDetector(
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => MovieDetailsScreen(movieId: movie.id),
                ),
              );
            },
            child: Container(
              width: 120,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: AppTheme.surfaceCardBackground,
                image: movie.posterPath != null
                    ? DecorationImage(
                        image: NetworkImage(
                          ApiConfig.getImageUrl(movie.posterPath, size: ApiConfig.posterSizeSmall),
                        ),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: movie.posterPath == null
                  ? const Center(
                      child: Icon(Icons.movie, size: 30, color: AppTheme.textSecondary),
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailsSection() {
    final runtime = _movieDetails!['runtime'];
    final releaseDate = _movieDetails!['release_date'];
    final genres = _movieDetails!['genres'] as List?;
    final voteAverage = _movieDetails!['vote_average'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          if (runtime != null) ...[
            _buildDetailRow('Durée', '$runtime min'),
            const Divider(height: 24),
          ],
          if (releaseDate != null) ...[
            _buildDetailRow('Date de sortie', releaseDate),
            const Divider(height: 24),
          ],
          if (genres != null && genres.isNotEmpty) ...[
            _buildDetailRow(
              'Genre',
              genres.map((g) => g['name']).join(', '),
            ),
            const Divider(height: 24),
          ],
          if (voteAverage != null)
            _buildDetailRow('Note', '${voteAverage.toStringAsFixed(1)}/10'),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 15,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  Widget _buildReviews() {
    if (_reviews.isEmpty) {
      return const Text(
        'Aucun avis disponible pour ce film.',
        style: TextStyle(color: AppTheme.textSecondary),
      );
    }

    return Column(
      children: _reviews.take(3).map((review) {
        final author = review['author'] ?? 'Utilisateur';
        final content = review['content'] ?? '';
        final rating = review['author_details']?['rating'];
        final createdAt = review['created_at'] ?? '';
        
        String timeAgo = 'Récemment';
        if (createdAt.isNotEmpty) {
          try {
            final date = DateTime.parse(createdAt);
            final diff = DateTime.now().difference(date);
            if (diff.inDays > 0) {
              timeAgo = 'Il y a ${diff.inDays} jour${diff.inDays > 1 ? 's' : ''}';
            } else if (diff.inHours > 0) {
              timeAgo = 'Il y a ${diff.inHours} heure${diff.inHours > 1 ? 's' : ''}';
            }
          } catch (e) {
          }
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surfaceCardBackground,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [AppTheme.primaryAccent, AppTheme.secondaryAccent],
                      ),
                    ),
                    child: Center(
                      child: Text(
                        author[0].toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          author,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        if (rating != null)
                          Row(
                            children: [
                              Icon(Icons.star, color: Colors.amber[600], size: 14),
                              const SizedBox(width: 4),
                              Text('$rating/10', style: const TextStyle(fontSize: 12)),
                            ],
                          ),
                      ],
                    ),
                  ),
                  Text(
                    timeAgo,
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                content.length > 200 ? '${content.substring(0, 200)}...' : content,
                style: const TextStyle(color: AppTheme.textSecondary, height: 1.4),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  void _showRatingDialog() {
    double tempRating = _userRating;
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.surfaceCardBackground,
          title: const Text(
            'Noter ce film',
            style: TextStyle(color: AppTheme.textPrimary),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tempRating > 0 ? '${tempRating.toInt()}/10' : 'Sélectionnez une note',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: tempRating > 0 ? AppTheme.primaryAccent : AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 4,
                children: List.generate(10, (index) {
                  return IconButton(
                    icon: Icon(
                      index < tempRating ? Icons.star : Icons.star_outline,
                      color: Colors.amber[600],
                      size: 28,
                    ),
                    onPressed: () {
                      setDialogState(() {
                        tempRating = index + 1.0;
                      });
                    },
                  );
                }),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: tempRating > 0 ? () async {
                final navigator = Navigator.of(context);
                final messenger = ScaffoldMessenger.of(context);
                
                await _watchlistService.rateMovie(widget.movieId, tempRating);
                setState(() {
                  _userRating = tempRating;
                });
                
                if (!mounted) return;
                navigator.pop();
                messenger.showSnackBar(
                  SnackBar(
                    content: Text('Note enregistrée : ${tempRating.toInt()}/10'),
                    backgroundColor: AppTheme.primaryAccent,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              } : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryAccent,
              ),
              child: const Text('Valider'),
            ),
          ],
        ),
      ),
    );
  }
}
