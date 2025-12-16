import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../services/api_service.dart';
import '../models/movie.dart';
import 'schedule_page.dart';

class MovieDetailPage extends StatefulWidget {
  final int movieId;

  const MovieDetailPage({super.key, required this.movieId});

  @override
  State<MovieDetailPage> createState() => _MovieDetailPageState();
}

class _MovieDetailPageState extends State<MovieDetailPage> {
  late Future<Movie> movieDetailFuture;
  YoutubePlayerController? _yt;

  final Color gold = const Color(0xFFD4AF37);

  @override
  void initState() {
    super.initState();
    movieDetailFuture = ApiService().fetchMovieDetail(widget.movieId);
  }

  @override
  void dispose() {
    _yt?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // ================== APPBAR ==================
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Text(
          "Detail Film",
          style: TextStyle(
            color: gold,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: IconThemeData(color: gold),
      ),

      // ================== BODY ==================
      body: FutureBuilder<Movie>(
        future: movieDetailFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final movie = snapshot.data!;
          final posterUrl = movie.poster.startsWith("http")
              ? movie.poster
              : "${ApiService.baseUrl}/posters/${movie.poster}";

          // YouTube ID
          final trailerId = YoutubePlayer.convertUrlToId(movie.trailerUrl);
          if (trailerId != null && _yt == null) {
            _yt = YoutubePlayerController(
              initialVideoId: trailerId,
              flags: const YoutubePlayerFlags(autoPlay: false),
            );
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ================== POSTER ==================
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        width: 230,
                        height: 330,
                        decoration: BoxDecoration(
                          border: Border.all(color: gold, width: 1.4),
                        ),
                        child: Image.network(
                          posterUrl,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ),

                // ================== TITLE ==================
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    movie.title,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: gold,
                    ),
                  ),
                ),

                const SizedBox(height: 6),

                // ================== INFO BAR ==================
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Icon(Icons.category, size: 18, color: gold),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          movie.genre,
                          style:
                              TextStyle(fontSize: 13, color: Colors.grey[800]),
                          maxLines: 1,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Icon(Icons.timer, size: 18, color: gold),
                      const SizedBox(width: 5),
                      Text(
                        "${movie.duration} mnt",
                        style: const TextStyle(fontSize: 13),
                      ),
                      const SizedBox(width: 10),
                      Icon(Icons.star, size: 18, color: gold),
                      const SizedBox(width: 5),
                      Text(
                        movie.rating.toString(),
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ================== TRAILER ==================
                if (_yt != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: gold, width: 1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          height: 170,
                          child: YoutubePlayer(
                            controller: _yt!,
                            showVideoProgressIndicator: true,
                          ),
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 16),

                // ================== DESCRIPTION ==================
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    movie.description,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[800],
                      height: 1.4,
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // ================== BUTTON GOLD ==================
                Center(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: gold,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 40),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 3,
                    ),
                    child: const Text(
                      "Lihat Jadwal",
                      style: TextStyle(fontSize: 16),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SchedulePage(movieId: movie.id),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }
}
