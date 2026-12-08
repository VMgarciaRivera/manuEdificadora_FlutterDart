import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../models/edificio_model.dart';
import '../models/edificio_request.dart';
import '../services/edificio_service.dart';

class EdificioProvider extends ChangeNotifier {
  EdificioProvider(this._edificioService);

  final EdificioService _edificioService;

  List<EdificioModel> _edificios = [];
  EdificioModel? _selectedEdificio;
  bool _isLoading = false;
  bool _isLoadingDetail = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<EdificioModel> get edificios => List.unmodifiable(_edificios);
  EdificioModel? get selectedEdificio => _selectedEdificio;
  bool get isLoading => _isLoading;
  bool get isLoadingDetail => _isLoadingDetail;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  Future<void> fetchEdificios() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _edificios = await _edificioService.getAll();
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'No se pudieron cargar los edificios.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<EdificioModel?> fetchEdificioById(String id) async {
    _isLoadingDetail = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final edificio = await _edificioService.getById(id);
      _selectedEdificio = edificio;
      _upsertInList(edificio);
      return edificio;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (_) {
      _errorMessage = 'No se pudo cargar el detalle del edificio.';
      return null;
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  Future<EdificioModel?> createEdificio(CreateEdificioRequest request) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await _edificioService.create(request);
      _upsertInList(created);
      return created;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (_) {
      _errorMessage = 'No se pudo crear el edificio.';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<EdificioModel?> updateEdificio(
    String id,
    UpdateEdificioRequest request,
  ) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _edificioService.update(id, request);
      _selectedEdificio = updated;
      _upsertInList(updated);
      return updated;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return null;
    } catch (_) {
      _errorMessage = 'No se pudo actualizar el edificio.';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> deleteEdificio(String id) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _edificioService.delete(id);
      _edificios.removeWhere((e) => e.id == id);
      if (_selectedEdificio?.id == id) {
        _selectedEdificio = null;
      }
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'No se pudo eliminar el edificio.';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void clear() {
    _edificios = [];
    _selectedEdificio = null;
    _errorMessage = null;
    _isLoading = false;
    _isLoadingDetail = false;
    _isSubmitting = false;
    notifyListeners();
  }

  void _upsertInList(EdificioModel edificio) {
    final index = _edificios.indexWhere((e) => e.id == edificio.id);
    if (index >= 0) {
      _edificios[index] = edificio;
    } else {
      _edificios.insert(0, edificio);
    }
  }
}
