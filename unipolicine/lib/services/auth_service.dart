import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

class AuthService {
  final _client = Supabase.instance.client;

  Future<void> signIn(String email, String password) async {
    await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Devuelve true si la sesión quedó iniciada (cuando no se pide
  /// confirmar el correo) y false si hay que confirmar el correo.
  Future<bool> signUp(String name, String email, String password) async {
    final res = await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {'full_name': name.trim()},
      emailRedirectTo: SupabaseConfig.redirectUrl,
    );
    return res.session != null;
  }

  /// Envía el correo de recuperación. El enlace abre la app
  /// (ResetPasswordScreen) gracias a [SupabaseConfig.redirectUrl].
  Future<void> resetPassword(String email) async {
    await _client.auth.resetPasswordForEmail(
      email.trim(),
      redirectTo: SupabaseConfig.redirectUrl,
    );
  }

  /// Cambia la contraseña del usuario con sesión (o con sesión de recuperación).
  Future<void> updatePassword(String newPassword) async {
    await _client.auth.updateUser(UserAttributes(password: newPassword));
  }

  /// Abre el navegador con el inicio de sesión de Google y regresa a la app.
  Future<void> signInWithGoogle() async {
    await _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: SupabaseConfig.redirectUrl,
    );
  }

  Future<void> signOut() => _client.auth.signOut();

  User? get currentUser => _client.auth.currentUser;

  /// Convierte cualquier error en un mensaje entendible.
  static String errorMessage(Object error) {
    final text = error.toString().toLowerCase();
    if (text.contains('host lookup') ||
        text.contains('socketexception') ||
        text.contains('clientexception') ||
        text.contains('timeout')) {
      return 'Sin conexión con el servidor. Revisa tu internet';
    }

    if (error is AuthException) {
      final msg = error.message.toLowerCase();
      final code = error.code ?? '';

      if (code == 'invalid_credentials' ||
          msg.contains('invalid login credentials')) {
        return 'Correo o contraseña incorrectos';
      }
      if (code == 'email_not_confirmed' ||
          msg.contains('email not confirmed')) {
        return 'Confirma tu correo antes de iniciar sesión';
      }
      if (code == 'email_address_invalid' ||
          (msg.contains('email address') && msg.contains('invalid'))) {
        return 'El correo no es válido. Revisa que esté bien escrito';
      }
      if (code == 'user_already_exists' || msg.contains('already registered')) {
        return 'Ya existe una cuenta con ese correo';
      }
      if (code == 'weak_password' || msg.contains('password should be')) {
        return 'La contraseña es muy débil (mínimo 6 caracteres)';
      }
      if (code == 'same_password' ||
          msg.contains('different from the old password')) {
        return 'La nueva contraseña debe ser distinta a la anterior';
      }
      if (code == 'otp_expired' || msg.contains('expired')) {
        return 'El enlace expiró. Solicita uno nuevo';
      }
      if (code == 'validation_failed' && msg.contains('provider')) {
        return 'El inicio con Google no está habilitado en Supabase';
      }
      if (msg.contains('provider is not enabled') ||
          msg.contains('unsupported provider')) {
        return 'El inicio con Google no está habilitado en Supabase';
      }
      if (code == 'over_email_send_rate_limit' ||
          msg.contains('rate limit') ||
          msg.contains('security purposes')) {
        return 'Demasiados intentos. Espera un momento e inténtalo de nuevo';
      }
      return 'No se pudo completar la solicitud. Inténtalo de nuevo';
    }
    return 'Ocurrió un error inesperado. Inténtalo de nuevo';
  }
}
