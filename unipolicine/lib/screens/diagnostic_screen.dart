import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../theme/app_theme.dart';

class _Check {
  final String title;
  final Future<String> Function() run;
  bool running = false;
  String? ok;
  String? error;

  _Check(this.title, this.run);
}

/// Pantalla de diagnóstico: comprueba cada parte de la conexión con Supabase
/// y dice exactamente qué falta si algo no funciona.
class DiagnosticScreen extends StatefulWidget {
  const DiagnosticScreen({super.key});

  @override
  State<DiagnosticScreen> createState() => _DiagnosticScreenState();
}

class _DiagnosticScreenState extends State<DiagnosticScreen> {
  final _db = Supabase.instance.client;
  late final List<_Check> _checks;

  @override
  void initState() {
    super.initState();
    _checks = [
      _Check('Conexión con el servidor', () async {
        final r = await _db.from('movies').select('id').limit(1);
        if (r.isEmpty) {
          throw Exception(
              'Conecta, pero la tabla movies está vacía. Ejecuta supabase_schema.sql');
        }
        return 'Conectado a ${SupabaseConfig.url}';
      }),
      _Check('Sesión iniciada', () async {
        final user = _db.auth.currentUser;
        if (user == null) throw Exception('No hay sesión iniciada');
        return user.email ?? user.id;
      }),
      _Check('Cartelera', () async {
        final r = await _db.from('movies').select('id');
        return '${r.length} títulos disponibles';
      }),
      _Check('Funciones (horarios)', () async {
        final r = await _db
            .from('showtimes')
            .select('id')
            .gte('starts_at', DateTime.now().toUtc().toIso8601String());
        if (r.isEmpty) {
          throw Exception(
              'No hay funciones futuras. Vuelve a generar los horarios (showtimes)');
        }
        return '${r.length} funciones próximas';
      }),
      _Check('Asientos ocupados (función RPC)', () async {
        final s = await _db.from('showtimes').select('id').limit(1);
        if (s.isEmpty) throw Exception('No hay funciones para probar');
        final res = await _db.rpc(
          'occupied_seats',
          params: {'p_showtime_id': s.first['id']},
        );
        return 'Funciona (${((res ?? []) as List).length} ocupados)';
      }),
      _Check('Perfil y puntos', () async {
        final uid = _db.auth.currentUser?.id;
        if (uid == null) throw Exception('No hay sesión iniciada');
        final p =
            await _db.from('profiles').select().eq('id', uid).maybeSingle();
        if (p == null) {
          throw Exception(
              'Tu usuario no tiene perfil. Ejecuta el script supabase_migracion_2.sql');
        }
        return '${p['points']} puntos';
      }),
      _Check('Mis boletos', () async {
        final r = await _db.from('tickets').select('id');
        return '${r.length} boletos comprados';
      }),
      _Check('Promociones', () async {
        final r = await _db.from('promotions').select('id');
        return '${r.length} promociones';
      }),
    ];
    _runAll();
  }

  String _errText(Object e) {
    if (e is PostgrestException) return '${e.message} (${e.code})';
    if (e is AuthException) return e.message;
    return e.toString().replaceFirst('Exception: ', '');
  }

  Future<void> _runAll() async {
    for (final c in _checks) {
      c.ok = null;
      c.error = null;
    }
    setState(() {});

    for (final c in _checks) {
      if (!mounted) return;
      setState(() => c.running = true);
      try {
        c.ok = await c.run();
      } catch (e) {
        c.error = _errText(e);
      }
      if (!mounted) return;
      setState(() => c.running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final done = _checks.every((c) => !c.running && (c.ok != null || c.error != null));
    final failed = _checks.where((c) => c.error != null).length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: const Text('Diagnóstico de conexión'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _runAll,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (done)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: failed == 0 ? Colors.green.shade50 : Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                failed == 0
                    ? 'Todo está conectado correctamente'
                    : '$failed ${failed == 1 ? 'prueba falló' : 'pruebas fallaron'}',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color:
                      failed == 0 ? Colors.green.shade800 : Colors.red.shade800,
                ),
              ),
            ),
          for (final c in _checks)
            Card(
              color: Colors.white,
              elevation: 0,
              child: ListTile(
                leading: c.running
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : c.error != null
                        ? const Icon(Icons.cancel, color: Colors.red)
                        : c.ok != null
                            ? const Icon(Icons.check_circle, color: Colors.green)
                            : const Icon(Icons.hourglass_empty,
                                color: AppTheme.textGrey),
                title: Text(c.title,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(
                  c.error ?? c.ok ?? 'Pendiente',
                  style: TextStyle(
                    fontSize: 12,
                    color: c.error != null ? Colors.red.shade700 : AppTheme.textGrey,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
