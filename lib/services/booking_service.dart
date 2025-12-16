import 'dart:convert'; // <-- WAJIB
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class BookingService {
  static Future<Map<String, dynamic>> bookTicket(
      int userId, int scheduleId, String seatCode) async {

    final res = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/booking.php"),
      body: {
        "user_id": userId.toString(),
        "schedule_id": scheduleId.toString(),
        "seat_code": seatCode,
      },
    );

    return Map<String, dynamic>.from(jsonDecode(res.body));
  }
}
