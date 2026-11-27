import 'package:flutter/foundation.dart';
import '../models/kos_model.dart';
import '../repositories/kos_repository.dart';

/// Provider untuk mengelola daftar kos milik pemilik pada Dashboard (Task T11).
class OwnerKosProvider extends ChangeNotifier {
  final KosRepository _repository;

  List<Kos> _ownerKosList = [];
  bool _isLoading = false;
  String? _errorMessage;

  OwnerKosProvider({KosRepository? repository})
      : _repository = repository ?? KosRepository();

  List<Kos> get ownerKosList => List.unmodifiable(_ownerKosList);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  bool get isEmpty => !_isLoading && !hasError && _ownerKosList.isEmpty;

  /// Memuat daftar kos milik [ownerId].
  Future<void> fetchOwnerKos(String ownerId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _ownerKosList = await _repository.getKosByOwner(ownerId);
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Menghapus properti kos milik pemilik. Mengembalikan `true` jika berhasil.
  Future<bool> deleteKos(String kosId) async {
    try {
      await _repository.deleteKos(kosId);
      _ownerKosList.removeWhere((kos) => kos.id == kosId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}