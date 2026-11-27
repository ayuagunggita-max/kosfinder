import 'package:flutter/foundation.dart';
import '../models/kos_model.dart';
import '../repositories/kos_repository.dart';

/// Provider untuk mengelola state katalog kos publik.
///
/// Mengelola status pemuatan (loading), data kos, pencarian lokasi,
/// filter harga maksimal & fasilitas, serta penanganan kesalahan jaringan
/// sesuai kriteria US01, US02, dan US03.
class KosProvider extends ChangeNotifier {
  final KosRepository _repository;

  List<Kos> _kosList = [];
  bool _isLoading = false;
  String? _errorMessage;

  String _searchQuery = '';
  int? _maxPrice;
  List<String> _selectedFacilities = [];

  KosProvider({KosRepository? repository})
      : _repository = repository ?? KosRepository();

  List<Kos> get kosList => _kosList;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  bool get isEmpty => !_isLoading && !hasError && _kosList.isEmpty;

  String get searchQuery => _searchQuery;
  int? get maxPrice => _maxPrice;
  List<String> get selectedFacilities => List.unmodifiable(_selectedFacilities);

  /// Menandakan apakah ada filter harga atau fasilitas yang sedang aktif.
  bool get hasActiveFilters =>
      _maxPrice != null || _selectedFacilities.isNotEmpty;

  /// Mengambil daftar kos dari repository sesuai pencarian/filter aktif.
  Future<void> fetchKosList() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (_searchQuery.isEmpty && !hasActiveFilters) {
        _kosList = await _repository.getKosList();
      } else {
        _kosList = await _repository.filterKos(
          query: _searchQuery,
          maxPrice: _maxPrice,
          facilities: _selectedFacilities,
        );
      }
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mencari kos berdasarkan kata kunci lokasi (US02-AC1, US02-AC2).
  Future<void> searchKosByLokasi(String query) async {
    _searchQuery = query.trim();
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (_searchQuery.isEmpty && !hasActiveFilters) {
        _kosList = await _repository.getKosList();
      } else if (!hasActiveFilters) {
        _kosList = await _repository.searchKosByLokasi(_searchQuery);
      } else {
        _kosList = await _repository.filterKos(
          query: _searchQuery,
          maxPrice: _maxPrice,
          facilities: _selectedFacilities,
        );
      }
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Menerapkan filter harga maksimal dan/atau fasilitas (US03-AC1).
  Future<void> applyFilters({
    int? maxPrice,
    List<String> facilities = const [],
  }) async {
    _maxPrice = maxPrice;
    _selectedFacilities = List<String>.from(facilities);
    await fetchKosList();
  }

  /// Mereset seluruh filter harga & fasilitas kembali ke kondisi awal (US03-AC2).
  Future<void> resetFilters() async {
    _maxPrice = null;
    _selectedFacilities = [];
    await fetchKosList();
  }

  /// Tombol coba lagi (*retry*) saat terjadi kegagalan jaringan (US01-AC3).
  Future<void> retry() => fetchKosList();
}