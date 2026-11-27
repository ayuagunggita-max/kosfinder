import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/supabase_client.dart';

/// Model ringan untuk merepresentasikan sesi pemilik kos yang login.
class OwnerUser {
  final String id;
  final String email;

  const OwnerUser({
    required this.id,
    required this.email,
  });
}

/// Repository untuk mengelola autentikasi pemilik kos menggunakan Supabase Auth.
class AuthRepository {
  final SupabaseClient? customClient;
  final Future<OwnerUser> Function(String email, String password)? customSignIn;
  final Future<OwnerUser> Function(String email, String password)? customSignUp;
  final Future<void> Function()? customSignOut;
  final OwnerUser? Function()? customCurrentUser;

  AuthRepository({
    this.customClient,
    this.customSignIn,
    this.customSignUp,
    this.customSignOut,
    this.customCurrentUser,
  });

  SupabaseClient get client => customClient ?? SupabaseConfig.client;

  /// Mengambil pengguna yang sedang login saat ini (null jika belum login).
  OwnerUser? get currentUser {
    final getter = customCurrentUser;
    if (getter != null) {
      return getter();
    }
    try {
      final user = client.auth.currentUser;
      if (user == null) return null;
      return OwnerUser(id: user.id, email: user.email ?? '');
    } catch (_) {
      return null;
    }
  }

  /// Login pemilik kos dengan email dan kata sandi.
  Future<OwnerUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final handler = customSignIn;
      if (handler != null) {
        return await handler(email.trim(), password);
      }

      final response = await client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      final user = response.user;
      if (user == null) {
        throw Exception('Login gagal. Silakan periksa kembali akun Anda.');
      }

      return OwnerUser(id: user.id, email: user.email ?? email.trim());
    } on AuthException catch (e) {
      throw Exception(_mapAuthError(e.message));
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Gagal terhubung ke layanan autentikasi.');
    }
  }

  /// Mendaftarkan akun pemilik kos baru.
  Future<OwnerUser> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final handler = customSignUp;
      if (handler != null) {
        return await handler(email.trim(), password);
      }

      final response = await client.auth.signUp(
        email: email.trim(),
        password: password,
      );

      final user = response.user;
      if (user == null) {
        throw Exception('Registrasi gagal. Silakan coba beberapa saat lagi.');
      }

      return OwnerUser(id: user.id, email: user.email ?? email.trim());
    } on AuthException catch (e) {
      throw Exception(_mapAuthError(e.message));
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Gagal mendaftarkan akun. Periksa koneksi internet Anda.');
    }
  }

  /// Keluar dari sesi pemilik kos.
  Future<void> signOut() async {
    try {
      final handler = customSignOut;
      if (handler != null) {
        await handler();
        return;
      }
      await client.auth.signOut();
    } catch (_) {
      throw Exception('Gagal keluar dari akun. Silakan coba lagi.');
    }
  }

  String _mapAuthError(String rawMessage) {
    final lower = rawMessage.toLowerCase();
    if (lower.contains('invalid login credentials')) {
      return 'Email atau kata sandi salah.';
    }
    if (lower.contains('already registered') ||
        lower.contains('user already exists')) {
      return 'Email sudah terdaftar. Silakan masuk menggunakan akun tersebut.';
    }
    if (lower.contains('password')) {
      return 'Kata sandi minimal 6 karakter.';
    }
    if (lower.contains('email')) {
      return 'Format email tidak valid.';
    }
    return rawMessage;
  }
}