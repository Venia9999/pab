import 'package:flutter/material.dart';
import '../models/schedule.dart';
import '../models/seat.dart';
import '../services/api_service.dart';
import '../services/booking_service.dart';
import '../services/notification_service.dart';

class SeatPage extends StatefulWidget {
  final Schedule schedule;

  const SeatPage({
    required this.schedule,
    super.key,
  });

  @override
  State<SeatPage> createState() => _SeatPageState();
}

class _SeatPageState extends State<SeatPage> {
  late Future<List<Seat>> futureSeats;
  String selectedSeat = '';
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    futureSeats = ApiService().fetchSeats(widget.schedule.id);
  }

  // refresh data setelah gagal / sukses
  void refreshSeats() {
    setState(() {
      futureSeats = ApiService().fetchSeats(widget.schedule.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pilih Kursi"),
      ),
      body: FutureBuilder<List<Seat>>(
        future: futureSeats,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final seats = snapshot.data!;
          return Column(
            children: [
              Expanded(
                child: GridView.count(
                  crossAxisCount: 8,
                  padding: const EdgeInsets.all(12),
                  children: seats.map((seat) {
                    final isSelected = selectedSeat == seat.seatCode;

                    Color color;
                    if (seat.isBooked) {
                      color = Colors.red;
                    } else if (isSelected) {
                      color = Colors.blue;
                    } else {
                      color = Colors.green;
                    }

                    return GestureDetector(
                      onTap: seat.isBooked
                          ? null
                          : () {
                              setState(() {
                                selectedSeat = seat.seatCode;
                              });
                            },
                      child: Container(
                        margin: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Center(
                          child: Text(
                            seat.seatCode,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              // BUTTON PESAN
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: ElevatedButton(
                  onPressed: (selectedSeat.isEmpty || isLoading)
                      ? null
                      : () async {
                          setState(() => isLoading = true);

                          final result = await BookingService.bookTicket(
                            1, // TODO: ganti userID dari login
                            widget.schedule.id,
                            selectedSeat,
                          );

                          setState(() => isLoading = false);

                          if (result["status"] == "ok") {
                            // notifikasi lokal
                            await NotificationService.show(
                              "Booking Sukses",
                              "Kursi $selectedSeat berhasil dipesan",
                            );

                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text("Sukses"),
                                content: Text(
                                  "Tiket berhasil dibuat.\nTicket ID: ${result['ticket_id']}",
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      Navigator.pop(context);
                                    },
                                    child: const Text("OK"),
                                  )
                                ],
                              ),
                            );

                            refreshSeats();
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  result["error"] ?? "Gagal memesan kursi",
                                ),
                              ),
                            );
                            refreshSeats();
                          }
                        },
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Pesan Kursi"),
                ),
              )
            ],
          );
        },
      ),
    );
  }
}
