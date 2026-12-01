import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../models/ticket.dart';
import '../models/user_profile.dart';
import '../services/cinema_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/category_tabs.dart';
import '../widgets/error_retry.dart';
import '../widgets/home_header.dart';
import '../widgets/movie_card.dart';
import '../widgets/next_function_card.dart';
import 'movie_detail_screen.dart';
import 'ticket_screen.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  static const _categories = ['cine', 'concierto', 'teatro'];

  final _service = CinemaService();
  int _category = 0;
  String _query = '';
  bool _loading = true;
  String? _error;
  List<Movie> _movies = [];
  UserProfile _profile = const UserProfile();
  Ticket? _nextTicket;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) setState(() => _loading = true);
    setState(() => _error = null);
    try {
      final movies = await _service.getMovies();
      final profile = await _service.getProfile();
      final tickets = await _service.getMyTickets();

      final now = DateTime.now();
      final upcoming = tickets
          .where((t) => t.showtime.startsAt.isAfter(now))
          .toList()
        ..sort((a, b) => a.showtime.startsAt.compareTo(b.showtime.startsAt));

      if (!mounted) return;
      setState(() {
        _movies = movies;
        _profile = profile;
        _nextTicket = upcoming.isEmpty ? null : upcoming.first;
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

  Future<void> _openMovie(Movie movie) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MovieDetailScreen(movie: movie)),
    );
    if (mounted) _load(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    final t = _nextTicket;
    return SafeArea(
      child: Column(
        children: [
          HomeHeader(points: _profile.points),
          Expanded(child: _body()),
          if (t != null)
            NextFunctionCard(
              title: t.showtime.movie?.title.toUpperCase() ?? '',
              date:
                  '${shortDate(t.showtime.startsAt)} / ${hourText(t.showtime.startsAt)} hrs',
              room: '${t.showtime.room} / Asientos: ${t.seats.join(', ')}',
              onViewTicket: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => TicketScreen(ticket: t)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return ErrorRetry(message: _error!, onRetry: () => _load());
    }

    final q = _query.trim().toLowerCase();
    final filtered = _movies
        .where((m) =>
            m.category == _categories[_category] &&
            m.title.toLowerCase().contains(q))
        .toList();
    final premieres = filtered.where((m) => m.isPremiere).toList();
    final others = filtered.where((m) => !m.isPremiere).toList();

    return RefreshIndicator(
      onRefresh: () => _load(silent: true),
      child: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: '¿Qué película buscas hoy?',
                hintStyle:
                    const TextStyle(color: AppTheme.textGrey, fontSize: 14),
                prefixIcon: const Icon(Icons.search, color: AppTheme.textGrey),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: AppTheme.fieldBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide:
                      const BorderSide(color: AppTheme.primary, width: 1.5),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          CategoryTabs(
            selected: _category,
            onChanged: (i) => setState(() => _category = i),
          ),
          if (filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                child: Text(
                  'No encontramos resultados',
                  style: TextStyle(color: AppTheme.textGrey),
                ),
              ),
            )
          else ...[
            if (premieres.isNotEmpty) _section('Estrenos para ti', premieres),
            if (others.isNotEmpty) _section('En cartelera', others),
          ],
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _section(String title, List<Movie> movies) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppTheme.primary,
            ),
          ),
        ),
        SizedBox(
          height: 220,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: movies.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, i) => MovieCard(
              movie: movies[i],
              onTap: () => _openMovie(movies[i]),
            ),
          ),
        ),
      ],
    );
  }
}
