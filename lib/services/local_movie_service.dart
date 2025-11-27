import 'dart:io';
import 'package:path_provider/path_provider.dart';

class LocalMovieService {
  static const Map<String, String> _localMovies = {
    'Taxi 5': 'taxi5.mp4',
    'taxi 5': 'taxi5.mp4',
    'TAXI 5': 'taxi5.mp4',
    'F1 the movie': 'f1_the_movie.mp4',
    'f1 the movie': 'f1_the_movie.mp4',
    'F1 The Movie': 'f1_the_movie.mp4',
    'F1': 'f1_the_movie.mp4',
  };

  static const Map<String, String> _movieUrls = {
    'Taxi 5': 'https://example.com/movies/taxi5.mp4',
    'F1 the movie': 'https://example.com/movies/f1_the_movie.mp4',
  };

  static bool hasLocalMovie(String movieTitle) {
    return _localMovies.containsKey(movieTitle);
  }

  static String? getLocalMovieFileName(String movieTitle) {
    return _localMovies[movieTitle];
  }

  static String? getMovieUrl(String movieTitle) {
    return _movieUrls[movieTitle];
  }

  static Future<String?> getLocalMoviePath(String movieTitle) async {
    final fileName = _localMovies[movieTitle];
    if (fileName == null) return null;

    try {
      final directory = await getApplicationDocumentsDirectory();
      final moviesDir = Directory('${directory.path}/ReelGood/Movies');
      final filePath = '${moviesDir.path}/$fileName';
      final file = File(filePath);

      if (await file.exists()) {
        return filePath;
      }

      final externalDir = Directory('/storage/emulated/0/Movies/ReelGood');
      final externalPath = '${externalDir.path}/$fileName';
      final externalFile = File(externalPath);

      if (await externalFile.exists()) {
        return externalPath;
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<bool> movieFileExists(String movieTitle) async {
    final path = await getLocalMoviePath(movieTitle);
    return path != null;
  }

  static List<String> getAvailableLocalMovies() {
    return _localMovies.keys.toList();
  }

  static Future<String> getMoviesDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    final moviesDir = Directory('${directory.path}/ReelGood/Movies');
    
    if (!await moviesDir.exists()) {
      await moviesDir.create(recursive: true);
    }
    
    return moviesDir.path;
  }
}
