import 'movie.dart';

class Showtime {
  final int id;
  final String room;
  final DateTime startsAt;
  final double price;
  final String format;
  final String cinemaName;
  final Movie? movie;

  const Showtime({
    required this.id,
    required this.room,
    required this.startsAt,
    required this.price,
    required this.format,
    required this.cinemaName,
    this.movie,
  });

  factory Showtime.fromJson(Map<String, dynamic> j) {
    final cinema = j['cinemas'];
    final movie = j['movies'];
    return Showtime(
      id: j['id'] as int,
      room: j['room'] as String,
      startsAt: DateTime.parse(j['starts_at'] as String).toLocal(),
      price: (j['price'] as num).toDouble(),
      format: (j['format'] ?? '2D') as String,
      cinemaName: cinema is Map ? (cinema['name'] ?? '') as String : '',
      movie: movie is Map<String, dynamic> ? Movie.fromJson(movie) : null,
    );
  }
}
