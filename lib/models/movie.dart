class Movie {
  final int id;
  final String title;
  final String poster;
  final String genre;
  final int duration;
  final double rating;
  final String description;
  final String trailerUrl;
  final String releaseDate;

  Movie({
    required this.id,
    required this.title,
    required this.poster,
    required this.genre,
    required this.duration,
    required this.rating,
    required this.description,
    required this.trailerUrl,
    required this.releaseDate,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: int.parse(json['id'].toString()),
      title: json['title'],
      poster: json['poster'],        // SUDAH URL FULL
      genre: json['genre'],
      duration: int.parse(json['duration'].toString()),
      rating: double.parse(json['rating'].toString()),
      description: json['description'],
      trailerUrl: json['trailer_url'],
      releaseDate: json['release_date'],
    );
  }
}
