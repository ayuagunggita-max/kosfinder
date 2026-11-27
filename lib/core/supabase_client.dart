import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Konfigurasi dan inisialisasi koneksi Supabase.
///
/// Membaca kredensial [SUPABASE_URL] dan [SUPABASE_ANON_KEY] dari `--dart-define`
/// agar tidak hardcoded dalam kode sumber dan menjaga keamanan aplikasi.
class SupabaseConfig {
  /// URL proyek Supabase yang diperoleh dari `--dart-define=SUPABASE_URL=...`.
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  /// Anon public key Supabase yang diperoleh dari `--dart-define=SUPABASE_ANON_KEY=...`.
  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Nama tabel utama kos di Supabase.
  static const String kosTable = 'kos';

  /// Memeriksa apakah kredensial Supabase sudah terisi.
  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  /// Menginisialisasi Supabase SDK jika kredensial tersedia.
  static Future<void> initialize({
    FlutterAuthClientOptions? authOptions,
  }) async {
    if (!isConfigured) {
      debugPrint(
        '[PERINGATAN] SUPABASE_URL atau SUPABASE_ANON_KEY belum diatur via --dart-define. '
        'Pastikan menyertakan parameter tersebut saat menjalankan aplikasi.',
      );
      return;
    }

    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabaseAnonKey,
      authOptions: authOptions ?? const FlutterAuthClientOptions(),
    );
  }

  /// Getter untuk mengakses SupabaseClient singleton.
  static SupabaseClient get client => Supabase.instance.client;
}

/// Shortcut getter untuk SupabaseClient yang mudah diakses dari layer repository/service.
SupabaseClient get supabase => Supabase.instance.client;
