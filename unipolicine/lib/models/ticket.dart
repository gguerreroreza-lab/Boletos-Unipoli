import '../utils/format.dart';
import 'showtime.dart';

class Ticket {
  final String id;
  final List<String> seats;
  final double total;
  final DateTime createdAt;
  final Showtime showtime;

  const Ticket({
    required this.id,
    required this.seats,
    required this.total,
    required this.createdAt,
    required this.showtime,
  });

  factory Ticket.fromJson(Map<String, dynamic> j) {
    final seats = List<String>.from(j['seats'] as List)..sort(seatCompare);
    return Ticket(
      id: j['id'] as String,
      seats: seats,
      total: (j['total'] as num).toDouble(),
      createdAt: DateTime.parse(j['created_at'] as String).toLocal(),
      showtime: Showtime.fromJson(j['showtimes'] as Map<String, dynamic>),
    );
  }

  String get code => id.substring(0, 8).toUpperCase();
}
