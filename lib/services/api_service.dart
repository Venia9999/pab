import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/movie.dart';
import '../models/schedule.dart';
import '../models/seat.dart';

class ApiService {
  static const String baseUrl = "http://10.0.2.2/cinema_crud/api";

  // 🔥 API KEY BERITA (NewsAPI)
  static const String newsApiKey = "06377f28b2454e4bb32f19e8a7117320";

  // ============================================================
  // GET MOVIES
  // ============================================================
  Future<List<Movie>> fetchMovies() async {
    final res = await http.get(Uri.parse("$baseUrl/movies.php"));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return List<Movie>.from(data['data'].map((m) => Movie.fromJson(m)));
    } else {
      throw Exception("Failed to load movies");
    }
  }

  // ============================================================
  // GET MOVIE DETAIL
  // ============================================================
  Future<Movie> fetchMovieDetail(int id) async {
    final res =
        await http.get(Uri.parse("$baseUrl/movie_detail.php?id=$id"));

    if (res.statusCode == 200) {
      final json = jsonDecode(res.body);

      if (json['status'] == 'ok') {
        return Movie.fromJson(json['movie']);
      } else {
        throw Exception("Movie not found");
      }
    }

    throw Exception("HTTP Error: ${res.statusCode}");
  }

  // ============================================================
  // GET SCHEDULES BY MOVIE ID
  // ============================================================
  Future<List<Schedule>> fetchSchedules(int movieId) async {
    final res = await http
        .get(Uri.parse("$baseUrl/schedules.php?movie_id=$movieId"));

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return List<Schedule>.from(
          data['data'].map((s) => Schedule.fromJson(s)));
    } else {
      throw Exception("Failed to load schedules");
    }
  }

  // ============================================================
  // GET SEATS BY SCHEDULE ID
  // ============================================================
  Future<List<Seat>> fetchSeats(int scheduleId) async {
    final res = await http
        .get(Uri.parse("$baseUrl/seats.php?schedule_id=$scheduleId"));

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return List<Seat>.from(data['data'].map((s) => Seat.fromJson(s)));
    } else {
      throw Exception("Failed to load seats");
    }
  }

  // ============================================================
  //  🔥 GET NEWS (SPOTLIGHT)
  // ============================================================
  Future<List<dynamic>> fetchNews() async {
    final url =
        "https://newsapi.org/v2/top-headlines?country=id&apiKey=$newsApiKey";

    final res = await http.get(Uri.parse(url));

    if (res.statusCode == 200) {
      final json = jsonDecode(res.body);
      return json["articles"]; // langsung list berita
    } else {
      throw Exception("Failed to load news");
    }
  }
}
