import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'reset_password_screen.dart';

/// Decide qué pantalla mostrar según la sesión de Supabase y reacciona en
/// tiempo real: iniciar sesión, cerrar sesión, sesión vencida, enlace de
/// recuperación de contraseña o confirmación de correo.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _auth = Supabase.instance.client.auth;
  late final StreamSubscription<AuthState> _sub;
  late Session? _session = _auth.currentSession;
  bool _recovery = false;

  @override
  void initState() {
    super.initState();
    _sub = _auth.onAuthStateChange.listen(_onAuthChange);
  }

  void _onAuthChange(AuthState data) {
    if (!mounted) return;
    final recovery = data.event == AuthChangeEvent.passwordRecovery;
    final hadSession = _session != null;
    final hasSession = data.session != null;

    // Si cambió el estado de la sesión, cierra las pantallas apiladas
    // (registro, recuperar contraseña, boleto, etc.).
    if (recovery || hadSession != hasSession) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }

    setState(() {
      _session = data.session;
      if (recovery) {
        _recovery = true;
      } else if (!hasSession) {
        _recovery = false;
      }
    });
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_recovery) {
      return ResetPasswordScreen(
        onDone: () => setState(() => _recovery = false),
      );
    }
    return _session == null ? const LoginScreen() : const HomeScreen();
  }
}
