class Schedule {
  final int id;
  final int movieId;
  final String studio;
  final String time;
  final int price;

  Schedule({
    required this.id,
    required this.movieId,
    required this.studio,
    required this.time,
    required this.price,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) {
    return Schedule(
      id: int.tryParse(json['id'].toString()) ?? 0,
      movieId: int.tryParse(json['movie_id'].toString()) ?? 0,
      studio: json['studio'] ?? '',
      time: json['time'] ?? '',
      price: int.tryParse(json['price'].toString()) ?? 0,
    );
  }
}
