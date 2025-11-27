import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class WatchlistService {
  static const String _watchlistKey = 'user_watchlist';
  static const String _ratingsKey = 'user_ratings';

  Future<bool> toggleWatchlist(int movieId) async {
    final prefs = await SharedPreferences.getInstance();
    final watchlist = await getWatchlist();
    
    if (watchlist.contains(movieId)) {
      watchlist.remove(movieId);
    } else {
      watchlist.add(movieId);
    }
    
    await prefs.setString(_watchlistKey, json.encode(watchlist));
    return watchlist.contains(movieId);
  }

  Future<bool> isInWatchlist(int movieId) async {
    final watchlist = await getWatchlist();
    return watchlist.contains(movieId);
  }

  Future<List<int>> getWatchlist() async {
    final prefs = await SharedPreferences.getInstance();
    final String? watchlistJson = prefs.getString(_watchlistKey);
    
    if (watchlistJson == null) return [];
    
    final List<dynamic> decoded = json.decode(watchlistJson);
    return decoded.cast<int>();
  }

  Future<void> rateMovie(int movieId, double rating) async {
    final prefs = await SharedPreferences.getInstance();
    final ratings = await getRatings();
    
    ratings[movieId.toString()] = rating;
    await prefs.setString(_ratingsKey, json.encode(ratings));
  }

  Future<double?> getMovieRating(int movieId) async {
    final ratings = await getRatings();
    return ratings[movieId.toString()];
  }

  Future<Map<String, double>> getRatings() async {
    final prefs = await SharedPreferences.getInstance();
    final String? ratingsJson = prefs.getString(_ratingsKey);
    
    if (ratingsJson == null) return {};
    
    final Map<String, dynamic> decoded = json.decode(ratingsJson);
    return decoded.map((key, value) => MapEntry(key, value.toDouble()));
  }
}
