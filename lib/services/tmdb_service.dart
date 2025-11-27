import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';
import 'api_config.dart';

class TmdbService {
  Future<List<Movie>> getTrendingMovies() async {
    try {
      final url = ApiConfig.buildUrl(ApiConfig.trendingMovies);
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];
        return results.map((json) => Movie.fromJson(json)).toList();
      } else {
        throw Exception('Erreur lors du chargement des films tendances');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<List<Movie>> getPopularMovies({int page = 1}) async {
    try {
      final url = ApiConfig.buildUrl(
        ApiConfig.popularMovies,
        params: {'page': page.toString()},
      );
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];
        return results.map((json) => Movie.fromJson(json)).toList();
      } else {
        throw Exception('Erreur lors du chargement des films populaires');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<List<Movie>> getTopRatedMovies({int page = 1}) async {
    try {
      final url = ApiConfig.buildUrl(
        ApiConfig.topRatedMovies,
        params: {'page': page.toString()},
      );
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];
        return results.map((json) => Movie.fromJson(json)).toList();
      } else {
        throw Exception('Erreur lors du chargement des films les mieux notés');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<List<Movie>> getUpcomingMovies({int page = 1}) async {
    try {
      final url = ApiConfig.buildUrl(
        ApiConfig.upcomingMovies,
        params: {'page': page.toString()},
      );
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];
        return results.map((json) => Movie.fromJson(json)).toList();
      } else {
        throw Exception('Erreur lors du chargement des films à venir');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<List<Movie>> searchMovies(String query, {int page = 1}) async {
    try {
      final url = ApiConfig.buildUrl(
        ApiConfig.searchMovies,
        params: {
          'query': query,
          'page': page.toString(),
        },
      );
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];
        return results.map((json) => Movie.fromJson(json)).toList();
      } else {
        throw Exception('Erreur lors de la recherche');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<List<Movie>> getMoviesByGenre(int genreId, {int page = 1}) async {
    try {
      final url = ApiConfig.buildUrl(
        '/discover/movie',
        params: {
          'with_genres': genreId.toString(),
          'page': page.toString(),
          'sort_by': 'popularity.desc',
        },
      );
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];
        return results.map((json) => Movie.fromJson(json)).toList();
      } else {
        throw Exception('Erreur lors du chargement des films par genre');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<Map<String, dynamic>> getMovieDetails(int movieId) async {
    try {
      final url = ApiConfig.buildUrl('/movie/$movieId');
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Erreur lors du chargement des détails du film');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<List<Movie>> getSimilarMovies(int movieId) async {
    try {
      final url = ApiConfig.buildUrl('/movie/$movieId/similar');
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];
        return results.map((json) => Movie.fromJson(json)).toList();
      } else {
        throw Exception('Erreur lors du chargement des films similaires');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getMovieCredits(int movieId) async {
    try {
      final url = ApiConfig.buildUrl('/movie/$movieId/credits');
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List cast = data['cast'] ?? [];
        return cast.map((actor) => actor as Map<String, dynamic>).toList();
      } else {
        throw Exception('Erreur lors du chargement des acteurs');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getMovieReviews(int movieId) async {
    try {
      final url = ApiConfig.buildUrl('/movie/$movieId/reviews');
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];
        return results.map((review) => review as Map<String, dynamic>).toList();
      } else {
        throw Exception('Erreur lors du chargement des avis');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getMovieVideos(int movieId) async {
    try {
      final url = ApiConfig.buildUrl('/movie/$movieId/videos');
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];
        return results.map((video) => video as Map<String, dynamic>).toList();
      } else {
        throw Exception('Erreur lors du chargement des vidéos');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }
}
