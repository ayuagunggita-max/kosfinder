import 'package:flutter/foundation.dart';
import '../models/kos_model.dart';
import '../repositories/kos_repository.dart';

/// Provider untuk mengelola daftar kos milik pemilik pada Dashboard (Task T11 & T12).
class OwnerKosProvider extends ChangeNotifier {
  final KosRepository _repository;

  List<Kos> _ownerKosList = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  OwnerKosProvider({KosRepository? repository})
      : _repository = repository ?? KosRepository();

  List<Kos> get ownerKosList => List.unmodifiable(_ownerKosList);
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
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

  /// Menambahkan properti kos baru. Mengembalikan `true` jika berhasil.
  Future<bool> addKos(Kos newKos) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await _repository.createKos(newKos);
      _ownerKosList.insert(0, created);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Memperbarui properti kos yang ada. Mengembalikan `true` jika berhasil.
  Future<bool> editKos(Kos updatedKos) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final saved = await _repository.updateKos(updatedKos);
      final index = _ownerKosList.indexWhere((item) => item.id == saved.id);
      if (index != -1) {
        _ownerKosList[index] = saved;
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSubmitting = false;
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