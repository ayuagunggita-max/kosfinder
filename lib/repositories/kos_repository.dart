import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/supabase_client.dart';
import '../models/kos_model.dart';

class KosRepository {
  final SupabaseClient? customClient;
  final Future<List<dynamic>> Function()? customFetcher;
  final Future<Kos> Function(Kos kos)? customCreator;
  final Future<Kos> Function(Kos kos)? customUpdater;
  final Future<void> Function(String id)? customDeleter;

  KosRepository({
    this.customClient,
    this.customFetcher,
    this.customCreator,
    this.customUpdater,
    this.customDeleter,
  });

  SupabaseClient get client => customClient ?? SupabaseConfig.client;

  Future<List<Kos>> getKosList() async {
    try {
      final fetcher = customFetcher;
      if (fetcher != null) {
        final data = await fetcher();
        return data
            .map((json) => Kos.fromJson(json as Map<String, dynamic>))
            .toList();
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

  /// Mengambil daftar kos milik pemilik tertentu berdasarkan [ownerId] (Task T11).
  Future<List<Kos>> getKosByOwner(String ownerId) async {
    try {
      final fetcher = customFetcher;
      if (fetcher != null) {
        final data = await fetcher();
        final allKos = data
            .map((json) => Kos.fromJson(json as Map<String, dynamic>))
            .toList();
        return allKos.where((kos) => kos.ownerId == ownerId).toList();
      }

      final response = await client
          .from(SupabaseConfig.kosTable)
          .select()
          .eq('owner_id', ownerId)
          .order('created_at', ascending: false);

      final List<dynamic> data = response as List<dynamic>;
      return data
          .map((item) => Kos.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Gagal memuat daftar kos milik Anda.');
    }
  }

  /// Menambahkan data properti kos baru ke Supabase (Task T12).
  Future<Kos> createKos(Kos kos) async {
    try {
      final creator = customCreator;
      if (creator != null) {
        return await creator(kos);
      }

      final payload = kos.toJson()..remove('id');
      final response = await client
          .from(SupabaseConfig.kosTable)
          .insert(payload)
          .select()
          .single();

      return Kos.fromJson(response);
    } on PostgrestException catch (e) {
      throw Exception('Gagal simpan (${e.code}): ${e.message}');
    } catch (e) {
      throw Exception('Gagal menambahkan data kos: $e');
    }
  }

  /// Memperbarui data properti kos yang sudah ada (Task T12).
  Future<Kos> updateKos(Kos kos) async {
    try {
      final updater = customUpdater;
      if (updater != null) {
        return await updater(kos);
      }

      final payload = kos.toJson()
        ..remove('id')
        ..remove('owner_id')
        ..remove('created_at');

      final response = await client
          .from(SupabaseConfig.kosTable)
          .update(payload)
          .eq('id', kos.id)
          .select()
          .single();

      return Kos.fromJson(response);
    } on PostgrestException catch (e) {
      throw Exception('Gagal ubah (${e.code}): ${e.message}');
    } catch (e) {
      throw Exception('Gagal memperbarui data kos: $e');
    }
  }

  /// Menghapus data kos berdasarkan [kosId] (Task T11).
  Future<void> deleteKos(String kosId) async {
    try {
      final deleter = customDeleter;
      if (deleter != null) {
        await deleter(kosId);
        return;
      }

      await client.from(SupabaseConfig.kosTable).delete().eq('id', kosId);
    } on PostgrestException catch (e) {
      throw Exception('Gagal hapus (${e.code}): ${e.message}');
    } catch (e) {
      throw Exception('Gagal menghapus data kos: $e');
    }
  }

  Future<List<Kos>> searchKosByLokasi(String query) async {
    try {
      final fetcher = customFetcher;
      if (fetcher != null) {
        final data = await fetcher();
        final allKos = data
            .map((json) => Kos.fromJson(json as Map<String, dynamic>))
            .toList();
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

  Future<List<Kos>> filterKos({
    String query = '',
    int? maxPrice,
    List<String> facilities = const [],
  }) async {
    try {
      final trimmedQuery = query.trim();
      final fetcher = customFetcher;

      if (fetcher != null) {
        final data = await fetcher();
        final allKos = data
            .map((json) => Kos.fromJson(json as Map<String, dynamic>))
            .toList();

        return allKos.where((kos) {
          final matchLokasi = trimmedQuery.isEmpty ||
              kos.lokasi.toLowerCase().contains(trimmedQuery.toLowerCase());
          final matchHarga = maxPrice == null || kos.harga <= maxPrice;
          final matchFasilitas = facilities.isEmpty ||
              facilities.every(
                    (req) => kos.fasilitas.any(
                      (f) => f.toLowerCase() == req.toLowerCase(),
                ),
              );
          return matchLokasi && matchHarga && matchFasilitas;
        }).toList();
      }

      var request = client.from(SupabaseConfig.kosTable).select();

      if (trimmedQuery.isNotEmpty) {
        request = request.ilike('location', '%$trimmedQuery%');
      }
      if (maxPrice != null) {
        request = request.lte('price', maxPrice);
      }
      if (facilities.isNotEmpty) {
        request = request.contains('facilities', facilities);
      }

      final response = await request.order('created_at', ascending: false);

      final List<dynamic> data = response as List<dynamic>;
      return data
          .map((item) => Kos.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Gagal memuat data kos. Periksa koneksi internet Anda.');
    }
  }
}