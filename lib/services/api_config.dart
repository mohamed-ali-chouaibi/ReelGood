class ApiConfig {
  static const String apiKey = '9594448701b2127977c501510803bb52';
  static const String accessToken = 'eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiI5NTk0NDQ4NzAxYjIxMjc5NzdjNTAxNTEwODAzYmI1MiIsIm5iZiI6MTc2MjYxMjMzOC4xNTY5OTk4LCJzdWIiOiI2OTBmNTQ3MmM3ZGRhNWM4MTNhMGMwOGEiLCJzY29wZXMiOlsiYXBpX3JlYWQiXSwidmVyc2lvbiI6MX0.OQYoisooXLU_Ii66I-NCjt-3RMf6mzmTIC93saw7cB0';
  
  static const String baseUrl = 'https://api.themoviedb.org/3';
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p';
  
  static const String posterSizeSmall = '/w185';
  static const String posterSizeMedium = '/w342';
  static const String posterSizeLarge = '/w500';
  static const String backdropSize = '/w780';
  static const String profileSize = '/w185';
  
  static const String trendingMovies = '/trending/movie/week';
  static const String popularMovies = '/movie/popular';
  static const String topRatedMovies = '/movie/top_rated';
  static const String upcomingMovies = '/movie/upcoming';
  static const String searchMovies = '/search/movie';
  static const String movieDetails = '/movie';
  static const String movieCredits = '/movie/{movie_id}/credits';
  static const String similarMovies = '/movie/{movie_id}/similar';
  
  static String getImageUrl(String? path, {String size = '/w500'}) {
    if (path == null || path.isEmpty) return '';
    return '$imageBaseUrl$size$path';
  }
  
  static String buildUrl(String endpoint, {Map<String, dynamic>? params}) {
    final uri = Uri.parse('$baseUrl$endpoint');
    final queryParams = {
      'api_key': apiKey,
      'language': 'fr-FR',
      ...?params,
    };
    return uri.replace(queryParameters: queryParams).toString();
  }
}
