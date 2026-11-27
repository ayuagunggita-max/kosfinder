import 'package:flutter/foundation.dart';
import '../models/kos_model.dart';
import '../repositories/kos_repository.dart';

/// Provider untuk mengelola state katalog kos publik.
///
/// Mengelola status pemuatan (loading), data kos, pencarian lokasi, dan
/// penanganan kesalahan jaringan sesuai kriteria US01-AC1, US01-AC2,
/// US01-AC3, US02-AC1, dan US02-AC2.
class KosProvider extends ChangeNotifier {
  final KosRepository _repository;

  List<Kos> _kosList = [];
  bool _isLoading = false;
  String? _errorMessage;

  /// Kata kunci pencarian lokasi saat ini (US02-AC1).
  String _searchQuery = '';

  KosProvider({KosRepository? repository})
      : _repository = repository ?? KosRepository();

  /// Daftar kos yang berhasil diambil.
  List<Kos> get kosList => _kosList;

  /// Status apakah data sedang dimuat dari server.
  bool get isLoading => _isLoading;

  /// Pesan kesalahan jika terjadi kegagalan jaringan atau server.
  String? get errorMessage => _errorMessage;

  /// Memeriksa apakah terjadi kesalahan saat memuat data.
  bool get hasError => _errorMessage != null;

  /// Memeriksa apakah katalog kos kosong (US01-AC2).
  bool get isEmpty => !_isLoading && !hasError && _kosList.isEmpty;

  /// Kata kunci pencarian lokasi yang sedang aktif (US02-AC1).
  String get searchQuery => _searchQuery;

  /// Mengambil daftar kos dari repository.
  ///
  /// Mengatur state [isLoading], [kosList], dan [errorMessage]
  /// serta memberitahu pendengar (listeners) untuk pembaruan UI.
  Future<void> fetchKosList() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _kosList = await _repository.getKosList();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mencari kos berdasarkan kata kunci lokasi secara case-insensitive (US02-AC1).
  ///
  /// Memperbarui [kosList] dengan hasil pencarian dan menyimpan [searchQuery].
  /// Jika [query] kosong, menampilkan seluruh daftar kos kembali.
  /// Jika hasil pencarian kosong, [isEmpty] bernilai true (US02-AC2).
  Future<void> searchKosByLokasi(String query) async {
    _searchQuery = query.trim();
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (_searchQuery.isEmpty) {
        _kosList = await _repository.getKosList();
      } else {
        _kosList = await _repository.searchKosByLokasi(_searchQuery);
      }
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Tombol coba lagi (*retry*) saat terjadi kegagalan jaringan (US01-AC3).
  Future<void> retry() => fetchKosList();
}
