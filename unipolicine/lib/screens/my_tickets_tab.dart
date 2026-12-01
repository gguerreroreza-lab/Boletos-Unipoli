import 'package:flutter/material.dart';
import '../models/ticket.dart';
import '../services/cinema_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/error_retry.dart';
import '../widgets/poster.dart';
import 'ticket_screen.dart';

class MyTicketsTab extends StatefulWidget {
  const MyTicketsTab({super.key});

  @override
  State<MyTicketsTab> createState() => _MyTicketsTabState();
}

class _MyTicketsTabState extends State<MyTicketsTab> {
  final _service = CinemaService();
  List<Ticket> _tickets = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) setState(() => _loading = true);
    setState(() => _error = null);
    try {
      final tickets = await _service.getMyTickets();
      if (!mounted) return;
      setState(() {
        _tickets = tickets;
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

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Mis Boletos',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppTheme.primary,
              ),
            ),
          ),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return ErrorRetry(message: _error!, onRetry: () => _load());
    }
    if (_tickets.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.confirmation_number_outlined,
                  size: 64, color: AppTheme.textGrey),
              SizedBox(height: 12),
              Text('Aún no tienes boletos',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              SizedBox(height: 4),
              Text('Compra tu primer boleto desde Inicio',
                  style: TextStyle(color: AppTheme.textGrey)),
            ],
          ),
        ),
      );
    }

    final now = DateTime.now();
    final upcoming = _tickets
        .where((t) => t.showtime.startsAt.isAfter(now))
        .toList()
      ..sort((a, b) => a.showtime.startsAt.compareTo(b.showtime.startsAt));
    final past =
        _tickets.where((t) => !t.showtime.startsAt.isAfter(now)).toList();

    return RefreshIndicator(
      onRefresh: () => _load(silent: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        children: [
          if (upcoming.isNotEmpty) ...[
            _title('Próximos'),
            for (final t in upcoming) _tile(t, false),
          ],
          if (past.isNotEmpty) ...[
            _title('Anteriores'),
            for (final t in past) _tile(t, true),
          ],
        ],
      ),
    );
  }

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(0, 12, 0, 8),
        child: Text(text,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
      );

  Widget _tile(Ticket t, bool past) {
    final s = t.showtime;
    final movie = s.movie;
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => TicketScreen(ticket: t)),
      ),
      child: Opacity(
        opacity: past ? 0.6 : 1,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              if (movie != null)
                Poster(
                    movie: movie,
                    width: 56,
                    height: 80,
                    radius: 8,
                    titleSize: 8),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(movie?.title ?? 'Boleto',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primary)),
                    const SizedBox(height: 2),
                    Text('${longDate(s.startsAt)} · ${hourText(s.startsAt)} hrs',
                        style: const TextStyle(fontSize: 12)),
                    Text('${s.cinemaName} · ${s.room}',
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.textGrey)),
                    Text('Asientos: ${t.seats.join(', ')}',
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const Icon(Icons.qr_code_2, color: AppTheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}
