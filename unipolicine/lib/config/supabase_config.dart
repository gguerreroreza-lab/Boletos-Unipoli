class SupabaseConfig {
  static const String url = 'https://baujcsxhfadtvpjgzmep.supabase.co';
  static const String publishableKey =
      'sb_publishable_XBYZz__PemjRDS8Pjj5diQ_LOz3hGfi';

  /// Enlace al que Supabase regresa a la app (confirmar correo, recuperar
  /// contraseña, Google). Debe coincidir con el intent-filter de
  /// AndroidManifest.xml y con "Redirect URLs" en Supabase.
  static const String redirectUrl = 'io.supabase.boletosunipoli://login-callback/';
}
