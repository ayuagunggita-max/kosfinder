import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/supabase_client.dart';
import '../models/kos_model.dart';

/// Repository untuk mengelola data kos dari Supabase.
///
/// Menangani pengambilan data katalog publik kos sesuai kriteria
/// US01-AC1, US01-AC2, US01-AC3, US02-AC1, dan US02-AC2.
class KosRepository {
  final SupabaseClient? customClient;
  final Future<List<Map<String, dynamic>>> Function()? customFetcher;

  KosRepository({
    this.customClient,
    this.customFetcher,
  });

  /// Mengambil client Supabase aktif atau fallback ke default singleton.
  SupabaseClient get client => customClient ?? SupabaseConfig.client;

  /// Mengambil daftar seluruh kos diurutkan dari yang terbaru (created_at descending).
  ///
  /// Melempar [Exception] dengan pesan ramah pengguna jika terjadi kesalahan koneksi.
  Future<List<Kos>> getKosList() async {
    try {
      final fetcher = customFetcher;
      if (fetcher != null) {
        final data = await fetcher();
        return data.map((json) => Kos.fromJson(json)).toList();
      }

      final response = await client
          .from(SupabaseConfig.kosTable)
          .select()
          .order('created_at', ascending: false);

      final List<dynamic> data = response as List<dynamic>;
      return data
          .map((item) => Kos.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Gagal memuat data kos. Periksa koneksi internet Anda.');
    }
  }

  /// Mencari kos berdasarkan kata kunci lokasi secara case-insensitive (US02-AC1).
  ///
  /// Ketika [customFetcher] tersedia (mode pengujian), pencarian dilakukan
  /// secara in-memory dengan mengabaikan huruf besar/kecil.
  /// Pada mode produksi, pencarian didelegasikan ke Supabase menggunakan
  /// operator `ilike` untuk efisiensi di sisi server.
  ///
  /// Melempar [Exception] dengan pesan ramah pengguna jika terjadi kesalahan koneksi.
  Future<List<Kos>> searchKosByLokasi(String query) async {
    try {
      final fetcher = customFetcher;
      if (fetcher != null) {
        final data = await fetcher();
        final allKos = data.map((json) => Kos.fromJson(json)).toList();
        final queryLower = query.toLowerCase();
        return allKos
            .where((kos) => kos.lokasi.toLowerCase().contains(queryLower))
            .toList();
      }

      final response = await client
          .from(SupabaseConfig.kosTable)
          .select()
          .ilike('location', '%$query%')
          .order('created_at', ascending: false);

      final List<dynamic> data = response as List<dynamic>;
      return data
          .map((item) => Kos.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Gagal memuat data kos. Periksa koneksi internet Anda.');
    }
  }
}
