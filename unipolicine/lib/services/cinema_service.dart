import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/movie.dart';
import '../models/promotion.dart';
import '../models/showtime.dart';
import '../models/ticket.dart';
import '../models/user_profile.dart';

class CinemaService {
  final _db = Supabase.instance.client;

  static const _ticketSelect = '*, showtimes(*, movies(*), cinemas(name))';

  Future<List<Movie>> getMovies() async {
    final data = await _db.from('movies').select().order('id');
    return data.map<Movie>((e) => Movie.fromJson(e)).toList();
  }

  Future<List<Showtime>> getShowtimes(int movieId) async {
    final data = await _db
        .from('showtimes')
        .select('*, cinemas(name)')
        .eq('movie_id', movieId)
        .gte('starts_at', DateTime.now().toUtc().toIso8601String())
        .order('starts_at');
    return data.map<Showtime>((e) => Showtime.fromJson(e)).toList();
  }

  Future<Set<String>> getOccupiedSeats(int showtimeId) async {
    final res = await _db.rpc(
      'occupied_seats',
      params: {'p_showtime_id': showtimeId},
    );
    return Set<String>.from((res ?? []) as List);
  }

  /// Compra los asientos y devuelve el id del boleto.
  Future<String> buyTicket(int showtimeId, List<String> seats) async {
    final res = await _db.rpc(
      'buy_ticket',
      params: {'p_showtime_id': showtimeId, 'p_seats': seats},
    );
    return res as String;
  }

  Future<List<Ticket>> getMyTickets() async {
    final data = await _db
        .from('tickets')
        .select(_ticketSelect)
        .order('created_at', ascending: false);
    return data.map<Ticket>((e) => Ticket.fromJson(e)).toList();
  }

  Future<Ticket> getTicket(String id) async {
    final data =
        await _db.from('tickets').select(_ticketSelect).eq('id', id).single();
    return Ticket.fromJson(data);
  }

  Future<List<Promotion>> getPromotions() async {
    final data = await _db.from('promotions').select().order('id');
    return data.map<Promotion>((e) => Promotion.fromJson(e)).toList();
  }

  Future<UserProfile> getProfile() async {
    final uid = _db.auth.currentUser?.id;
    if (uid == null) return const UserProfile();
    final data =
        await _db.from('profiles').select().eq('id', uid).maybeSingle();
    return data == null ? const UserProfile() : UserProfile.fromJson(data);
  }

  static String errorMessage(Object e) {
    if (e is PostgrestException) {
      if (e.code == '23505') {
        return 'Uno o más asientos ya fueron ocupados. Elige otros';
      }
      if (e.message.contains('not_authenticated')) {
        return 'Inicia sesión para continuar';
      }
      if (e.message.contains('showtime_started')) {
        return 'Esta función ya comenzó. Elige otro horario';
      }
      if (e.message.contains('invalid_seats')) {
        return 'Los asientos seleccionados no son válidos';
      }
      if (e.code == 'PGRST202' || e.code == 'PGRST205' || e.code == '42P01') {
        return 'Faltan tablas o funciones en Supabase. Ejecuta los scripts SQL';
      }
      return 'No se pudo completar la operación. Inténtalo de nuevo';
    }
    final text = e.toString().toLowerCase();
    if (text.contains('host lookup') ||
        text.contains('socketexception') ||
        text.contains('clientexception') ||
        text.contains('timeout')) {
      return 'Sin conexión con el servidor. Revisa tu internet';
    }
    return 'Ocurrió un error inesperado. Inténtalo de nuevo';
  }
}
