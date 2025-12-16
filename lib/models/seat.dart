class Seat {
  final int id;
  final String seatCode;
  final bool isBooked;

  Seat({required this.id, required this.seatCode, required this.isBooked});

  factory Seat.fromJson(Map<String,dynamic> json) {
    return Seat(
      id: int.parse(json['id'].toString()),
      seatCode: json['seat_code'] ?? '',
      isBooked: (json['is_booked'].toString() == '1' || json['is_booked'].toString().toLowerCase()=='true'),
    );
  }
}
