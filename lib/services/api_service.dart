import 'package:dio/dio.dart';
import '../models/movie.dart';

class ApiService {
  final Dio _dio = Dio();
  final String apiKey = "033f41c76e8dac4cf4c46e151429ad8e";
  final String baseUrl = "https://api.themoviedb.org/3";

  Future<List<Movie>> searchMovies(String query) async {
    try {
      final response = await _dio.get(
        "$baseUrl/search/movie",
        queryParameters: {
          "api_key": apiKey,
          "query": query,
        },
      );

      List results = response.data["results"];
      return results.map((e) => Movie.fromJson(e)).toList();
    } catch (e) {
      print("Error: $e");
      return [];
    }
  }
}
