import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../models/showtime.dart';
import '../services/cinema_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/error_retry.dart';
import '../widgets/poster.dart';
import 'seat_selection_screen.dart';

class MovieDetailScreen extends StatefulWidget {
  final Movie movie;

  const MovieDetailScreen({super.key, required this.movie});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  final _service = CinemaService();
  List<Showtime> _showtimes = [];
  DateTime? _day;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await _service.getShowtimes(widget.movie.id);
      if (!mounted) return;
      setState(() {
        _showtimes = list;
        _day = list.isEmpty ? null : _dayOf(list.first.startsAt);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = CinemaService.errorMessage(e);
        _loading = false;
      });
    }
  }

  List<DateTime> get _days {
    final set = <DateTime>{for (final s in _showtimes) _dayOf(s.startsAt)};
    return set.toList()..sort();
  }

  void _openSeats(Showtime s) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SeatSelectionScreen(movie: widget.movie, showtime: s),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: Text(movie.title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Poster(movie: movie, width: 110, height: 160),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _chip(movie.rating),
                        if (movie.genre.isNotEmpty) _chip(movie.genre),
                        if (movie.durationText.isNotEmpty)
                          _chip(movie.durationText),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (movie.synopsis.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Text('Sinopsis',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(movie.synopsis,
                style: const TextStyle(color: AppTheme.textGrey, height: 1.35)),
          ],
          const SizedBox(height: 20),
          const Text('Funciones',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          _showtimesSection(),
        ],
      ),
    );
  }

  Widget _chip(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.fieldBorder),
        ),
        child: Text(text, style: const TextStyle(fontSize: 11)),
      );

  Widget _showtimesSection() {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return SizedBox(
        height: 200,
        child: ErrorRetry(message: _error!, onRetry: _load),
      );
    }
    if (_showtimes.isEmpty || _day == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Text('No hay funciones disponibles por ahora',
              style: TextStyle(color: AppTheme.textGrey)),
        ),
      );
    }

    final byCinema = <String, List<Showtime>>{};
    for (final s in _showtimes.where((s) => sameDay(s.startsAt, _day!))) {
      byCinema.putIfAbsent(s.cinemaName, () => []).add(s);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 64,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _days.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final d = _days[i];
              final selected = sameDay(d, _day!);
              return GestureDetector(
                onTap: () => setState(() => _day = d),
                child: Container(
                  width: 56,
                  decoration: BoxDecoration(
                    color: selected ? AppTheme.primary : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? AppTheme.primary : AppTheme.fieldBorder,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        weekdayShort(d),
                        style: TextStyle(
                          fontSize: 11,
                          color: selected ? Colors.white70 : AppTheme.textGrey,
                        ),
                      ),
                      Text(
                        '${d.day}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: selected ? Colors.white : AppTheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        for (final entry in byCinema.entries) ...[
          Row(
            children: [
              const Icon(Icons.location_on_outlined,
                  size: 18, color: AppTheme.primary),
              const SizedBox(width: 4),
              Text(entry.key,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, color: AppTheme.primary)),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final s in entry.value)
                InkWell(
                  onTap: () => _openSeats(s),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.primary),
                    ),
                    child: Column(
                      children: [
                        Text(
                          hourText(s.startsAt),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primary,
                          ),
                        ),
                        Text(
                          '${s.format} · ${money(s.price)}',
                          style: const TextStyle(
                              fontSize: 10, color: AppTheme.textGrey),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}
